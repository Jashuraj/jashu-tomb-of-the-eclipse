// Local D1-compatible SQLite adapter + HTTP server running the exact Cloudflare Worker.
// Requires Node >= 22 (uses built-in node:sqlite DatabaseSync). Zero npm installs needed.
import http from "node:http";
import fs from "node:fs";
import path from "node:path";
import { DatabaseSync } from "node:sqlite";
import worker from "./src/worker.js";

export function createSqliteD1(dbPath = ":memory:") {
	const db = new DatabaseSync(dbPath);
	db.exec("PRAGMA foreign_keys = ON;");
	const migDir = path.resolve(import.meta.dirname, "migrations");
	for (const fname of ["0001_init.sql", "0002_t048_compliance_security.sql"]) {
		const mp = path.join(migDir, fname);
		if (fs.existsSync(mp)) {
			db.exec(fs.readFileSync(mp, "utf8"));
		}
	}

	function makeStmt(sql, params = []) {
		return {
			bind(...args) {
				return makeStmt(sql, args);
			},
			async first() {
				const st = db.prepare(sql);
				const row = st.get(...params);
				return row === undefined ? null : row;
			},
			async all() {
				const st = db.prepare(sql);
				const rows = st.all(...params);
				return { results: rows, success: true };
			},
			async run() {
				const st = db.prepare(sql);
				const info = st.run(...params);
				return { success: true, meta: { changes: info.changes, last_row_id: info.lastInsertRowid } };
			},
		};
	}

	return {
		raw: db,
		prepare(sql) {
			return makeStmt(sql, []);
		},
		async exec(sql) {
			db.exec(sql);
		},
		close() {
			db.close();
		},
	};
}

export function startLocalServer(opts = {}) {
	const port = Number(opts.port ?? process.env.PORT ?? 8787);
	const host = opts.host ?? "127.0.0.1";
	const dbPath = opts.dbPath ?? process.env.DB_PATH ?? path.resolve(import.meta.dirname, "local_leaderboard.sqlite");
	const d1 = createSqliteD1(dbPath);
	const env = {
		DB: d1,
		ENVIRONMENT: opts.environment ?? process.env.ENVIRONMENT ?? "development",
		ALLOWED_ORIGIN: "*",
		TOKEN_TTL_DAYS: "90",
		RATE_LIMIT_PER_MIN: String(opts.rateLimitPerMin ?? 600),
		REGISTER_LIMIT_PER_MIN: String(opts.registerLimitPerMin ?? 100),
		QUIET_LOGS: opts.quietLogs ? "1" : "0",
		...(opts.envOverrides || {}),
	};

	const server = http.createServer(async (req, res) => {
		const url = `http://${req.headers.host || `${host}:${port}`}${req.url || "/"}`;
		const chunks = [];
		for await (const ch of req) chunks.push(ch);
		const body = chunks.length > 0 ? Buffer.concat(chunks) : undefined;
		const headers = new Headers();
		for (const [k, v] of Object.entries(req.headers)) {
			if (typeof v === "string") headers.set(k, v);
		}
		if (!headers.has("X-Forwarded-For")) {
			headers.set("X-Forwarded-For", req.socket.remoteAddress || "127.0.0.1");
		}
		const fetchReq = new Request(url, {
			method: req.method,
			headers,
			body: req.method === "GET" || req.method === "HEAD" ? undefined : body,
		});
		const fetchRes = await worker.fetch(fetchReq, env);
		const respBuf = Buffer.from(await fetchRes.arrayBuffer());
		const respHeaders = {};
		fetchRes.headers.forEach((v, k) => { respHeaders[k] = v; });
		res.writeHead(fetchRes.status, respHeaders);
		res.end(respBuf);
	});

	return new Promise((resolve) => {
		server.listen(port, host, () => {
			resolve({ server, d1, url: `http://${host}:${port}`, close: () => new Promise((r) => server.close(() => { d1.close(); r(); })) });
		});
	});
}

if (import.meta.url === `file:///${process.argv[1].replace(/\\/g, "/")}`) {
	const started = await startLocalServer();
	console.log(`JASHU Leaderboard local Worker+SQLite listening at ${started.url}`);
}
