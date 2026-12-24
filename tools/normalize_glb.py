#!/usr/bin/env python3
"""Converts a KHR_mesh_quantization / KHR_texture_transform / EXT_texture_webp GLB
into a clean, zero-extension, Godot 4.7.2-native glTF 2.0 binary (.glb) scaled to
target human height with boots planted at Y=0.0 and centered at X=0, Z=0.
"""

from __future__ import annotations

import io
import json
import struct
import sys
from pathlib import Path
import numpy as np
from PIL import Image


def _read_accessor(raw_bin: bytes, g: dict, acc_idx: int) -> np.ndarray:
    ac = g["accessors"][acc_idx]
    bv = g["bufferViews"][ac["bufferView"]]
    count = int(ac["count"])
    comp = int(ac["componentType"])
    atype = ac["type"]
    n_comp = {"SCALAR": 1, "VEC2": 2, "VEC3": 3, "VEC4": 4}[atype]
    dtype_map = {5120: np.int8, 5121: np.uint8, 5122: np.int16, 5123: np.uint16, 5125: np.uint32, 5126: np.float32}
    dt = dtype_map[comp]
    item_sz = np.dtype(dt).itemsize
    bv_off = int(bv.get("byteOffset", 0))
    ac_off = int(ac.get("byteOffset", 0))
    stride = int(bv.get("byteStride") or (n_comp * item_sz))
    start = bv_off + ac_off
    buf = np.frombuffer(raw_bin[start:start + stride * count], dtype=np.uint8).reshape(count, stride)
    vals = np.frombuffer(buf[:, :n_comp * item_sz].tobytes(), dtype=dt).reshape(count, n_comp)
    if ac.get("normalized", False):
        if comp == 5120:
            return np.maximum(vals.astype(np.float32) / 127.0, -1.0)
        if comp == 5121:
            return vals.astype(np.float32) / 255.0
        if comp == 5122:
            return np.maximum(vals.astype(np.float32) / 32767.0, -1.0)
        if comp == 5123:
            return vals.astype(np.float32) / 65535.0
    return vals.copy()


def _pad4(b: bytes, fill: bytes = b"\x00") -> bytes:
    rem = len(b) % 4
    return b if rem == 0 else b + fill * (4 - rem)


def normalize_glb(src: Path, dst: Path, target_height_m: float = 1.85) -> None:
    data = src.read_bytes()
    magic, ver, _ = struct.unpack_from("<III", data, 0)
    if magic != 0x46546C67 or ver != 2:
        raise ValueError(f"Unsupported GLB header: magic={hex(magic)} ver={ver}")
    clen, _ = struct.unpack_from("<II", data, 12)
    g = json.loads(data[20:20 + clen])
    bin_chunk_hdr = 20 + clen
    blen, _ = struct.unpack_from("<II", data, bin_chunk_hdr)
    raw_bin = data[bin_chunk_hdr + 8:bin_chunk_hdr + 8 + blen]

    prim = g["meshes"][0]["primitives"][0]
    attrs = prim["attributes"]
    pos_raw = _read_accessor(raw_bin, g, attrs["POSITION"]).astype(np.float32)
    nrm_raw = _read_accessor(raw_bin, g, attrs["NORMAL"]).astype(np.float32)
    tan_raw = _read_accessor(raw_bin, g, attrs["TANGENT"]).astype(np.float32) if "TANGENT" in attrs else None
    uv_raw = _read_accessor(raw_bin, g, attrs["TEXCOORD_0"]).astype(np.float32)
    idx_raw = _read_accessor(raw_bin, g, prim["indices"]).reshape(-1).astype(np.uint16)

    # Apply original node scale/translation, then re-center cleanly onto Y=0, height=target_height_m.
    node0 = g["nodes"][0]
    ns = np.array(node0.get("scale", [1.0, 1.0, 1.0]), dtype=np.float32)
    nt = np.array(node0.get("translation", [0.0, 0.0, 0.0]), dtype=np.float32)
    pos = pos_raw * ns + nt
    pmin = pos.min(axis=0)
    pmax = pos.max(axis=0)
    cur_h = max(float(pmax[1] - pmin[1]), 1e-5)
    sc = target_height_m / cur_h
    cx = float(pmin[0] + pmax[0]) * 0.5
    cz = float(pmin[2] + pmax[2]) * 0.5
    pos = np.column_stack([(pos[:, 0] - cx) * sc, (pos[:, 1] - float(pmin[1])) * sc, (pos[:, 2] - cz) * sc]).astype(np.float32)

    # Recompute smooth area-weighted vertex normals directly from dequantized float32 triangles
    # so zero quantized-int8 seam artifacts or flipped face lighting patches appear!
    p0 = pos[idx_raw[0::3]]
    p1 = pos[idx_raw[1::3]]
    p2 = pos[idx_raw[2::3]]
    face_n = np.cross(p1 - p0, p2 - p0)
    nrm = np.zeros_like(pos, dtype=np.float32)
    np.add.at(nrm, idx_raw[0::3], face_n)
    np.add.at(nrm, idx_raw[1::3], face_n)
    np.add.at(nrm, idx_raw[2::3], face_n)
    n_len = np.maximum(np.linalg.norm(nrm, axis=1, keepdims=True), 1e-6)
    nrm = (nrm / n_len).astype(np.float32)
    tan = None

    # Pre-apply KHR_texture_transform on UV0 cleanly.
    mat_in = g["materials"][0]
    bc_ext = mat_in.get("pbrMetallicRoughness", {}).get("baseColorTexture", {}).get("extensions", {}).get("KHR_texture_transform", {})
    uv_off = np.array(bc_ext.get("offset", [0.0, 0.0]), dtype=np.float32)
    uv_scl = np.array(bc_ext.get("scale", [1.0, 1.0]), dtype=np.float32)
    uv = (uv_raw * uv_scl + uv_off).astype(np.float32)

    # Decode WebP PBR textures -> standard JPEG/PNG (baseColor/normal 2048, MR 1024).
    out_bin = bytearray()
    buffer_views: list[dict] = []
    accessors: list[dict] = []
    images_out: list[dict] = []
    textures_out: list[dict] = []

    def _add_bv(payload: bytes, target: int | None = None) -> int:
        nonlocal out_bin
        # Align to 4-byte boundary.
        while len(out_bin) % 4 != 0:
            out_bin.append(0)
        bv = {"buffer": 0, "byteOffset": len(out_bin), "byteLength": len(payload)}
        if target is not None:
            bv["target"] = target
        out_bin.extend(payload)
        idx = len(buffer_views)
        buffer_views.append(bv)
        return idx

    def _add_acc(arr: np.ndarray, comp: int, atype: str, target: int, include_minmax: bool = False) -> int:
        bv_idx = _add_bv(arr.tobytes(), target)
        ac = {"bufferView": bv_idx, "componentType": comp, "count": int(arr.shape[0]), "type": atype}
        if include_minmax:
            ac["min"] = [float(x) for x in arr.min(axis=0)] if arr.ndim > 1 else [float(arr.min())]
            ac["max"] = [float(x) for x in arr.max(axis=0)] if arr.ndim > 1 else [float(arr.max())]
        idx = len(accessors)
        accessors.append(ac)
        return idx

    pos_acc = _add_acc(pos, 5126, "VEC3", 34962, include_minmax=True)
    nrm_acc = _add_acc(nrm, 5126, "VEC3", 34962)
    uv_acc = _add_acc(uv, 5126, "VEC2", 34962)
    out_attrs = {"POSITION": pos_acc, "NORMAL": nrm_acc, "TEXCOORD_0": uv_acc}
    if tan is not None:
        out_attrs["TANGENT"] = _add_acc(tan, 5126, "VEC4", 34962)
    idx_acc = _add_acc(idx_raw, 5123, "SCALAR", 34963, include_minmax=True)

    # Read exact texture -> image indices from the source material (exports vary ordering!).
    src_texs = g.get("textures", [])
    def _tex_img_idx(tex_ref: dict | None) -> int | None:
        if not tex_ref or "index" not in tex_ref:
            return None
        t = src_texs[int(tex_ref["index"])]
        if "source" in t:
            return int(t["source"])
        ext = t.get("extensions", {}).get("EXT_texture_webp", {})
        if "source" in ext:
            return int(ext["source"])
        return None

    pbr_in = mat_in.get("pbrMetallicRoughness", {})
    bc_img_i = _tex_img_idx(pbr_in.get("baseColorTexture"))
    mr_img_i = _tex_img_idx(pbr_in.get("metallicRoughnessTexture"))
    nm_img_i = _tex_img_idx(mat_in.get("normalTexture"))

    # Convert images using each image's real semantic role (baseColor/normal 2048, MR 1024).
    for i, im_in in enumerate(g.get("images", [])):
        bv_in = g["bufferViews"][im_in["bufferView"]]
        bo = int(bv_in.get("byteOffset", 0))
        im_bytes = raw_bin[bo:bo + int(bv_in["byteLength"])]
        pic = Image.open(io.BytesIO(im_bytes)).convert("RGB")
        is_normal = (i == nm_img_i)
        is_mr = (i == mr_img_i)
        max_dim = 1024 if is_mr else 2048
        if pic.width > max_dim or pic.height > max_dim:
            pic = pic.resize((max_dim, max_dim), Image.Resampling.LANCZOS)
        buf = io.BytesIO()
        if is_normal or is_mr:
            # Lossless PNG preserves exact normal vectors AND exact linear metallic/roughness channels!
            pic.save(buf, format="PNG", optimize=True)
            mime = "image/png"
        else:
            pic.save(buf, format="JPEG", quality=92, optimize=True)
            mime = "image/jpeg"
        enc = buf.getvalue()
        img_bv = _add_bv(enc)
        images_out.append({"bufferView": img_bv, "mimeType": mime})
        textures_out.append({"source": i})
        role = "normal" if is_normal else ("mr" if is_mr else "baseColor")
        print(f"[IMG {i} {role}] {pic.size} {mime} {len(enc) // 1024} KB")

    new_mat: dict = {
        "name": "JashuMat",
        "doubleSided": True,
        "pbrMetallicRoughness": {
            "metallicFactor": 1.0,
            "roughnessFactor": 1.0,
        },
    }
    if bc_img_i is not None:
        new_mat["pbrMetallicRoughness"]["baseColorTexture"] = {"index": bc_img_i}
    if mr_img_i is not None:
        new_mat["pbrMetallicRoughness"]["metallicRoughnessTexture"] = {"index": mr_img_i}
    if nm_img_i is not None:
        new_mat["normalTexture"] = {"index": nm_img_i, "scale": 1.0}

    gltf = {
        "asset": {"version": "2.0", "generator": "jashu_normalize_glb"},
        "scene": 0,
        "scenes": [{"nodes": [0]}],
        "nodes": [{"name": "JashuMesh", "mesh": 0}],
        "meshes": [{"name": "JashuMesh", "primitives": [{"attributes": out_attrs, "indices": idx_acc, "material": 0}]}],
        "materials": [new_mat],
        "textures": textures_out,
        "images": images_out,
        "accessors": accessors,
        "bufferViews": buffer_views,
        "buffers": [{"byteLength": len(out_bin)}],
    }

    json_bytes = _pad4(json.dumps(gltf, separators=(",", ":")).encode("utf-8"), b" ")
    bin_bytes = _pad4(bytes(out_bin), b"\x00")
    total_len = 12 + 8 + len(json_bytes) + 8 + len(bin_bytes)

    dst.parent.mkdir(parents=True, exist_ok=True)
    with open(dst, "wb") as wf:
        wf.write(struct.pack("<III", 0x46546C67, 2, total_len))
        wf.write(struct.pack("<II", len(json_bytes), 0x4E4F534A))
        wf.write(json_bytes)
        wf.write(struct.pack("<II", len(bin_bytes), 0x004E4942))
        wf.write(bin_bytes)

    print(f"[GLB] Wrote {dst} ({total_len / 1048576:.2f} MB), bbox_y=[0.00, {target_height_m:.2f}], verts={len(pos)}, tris={len(idx_raw) // 3}")


if __name__ == "__main__":
    s = Path(sys.argv[1]) if len(sys.argv) > 1 else Path("raw_art/JASHU 3D model 15k traingle.glb")
    d = Path(sys.argv[2]) if len(sys.argv) > 2 else Path("assets/models/jashu_15k.glb")
    normalize_glb(s, d)
