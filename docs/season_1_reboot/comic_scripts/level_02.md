# Level 02 — Hall of Erased Faces (Canonical Production Screenplay)

> **Source of truth:** Extracted verbatim from Part C of `raw_art/STORY NOVELS/STORY/JASHU_TOMB_OF_THE_ECLIPSE_WRITING_MASTER (2).md` (lines 1380–1787).  
> **Novel status:** APPROVED (Draft 2)  
> **Gameplay design status:** APPROVED  
> **Production screenplay status:** APPROVED (Draft 1 — 2026-12-25)  
> **Comic artwork status:** NOT STARTED  
> **Voice production status:** NOT STARTED  
> **Godot implementation status:** BLOCKED BY LEVEL 01 QUALITY GATE  
> **Protected file (`D08`):** Never open, format, modify, restore, migrate, sort, or rewrite `data/levels/s1_l02.json`.

---

# PART C — LEVEL 02 PRODUCTION SCREENPLAY

**Screenplay status:** Draft 1 — approved by user on 25 December 2026  
**Source story:** Level 02 — *Hall of Erased Faces*, approved Novel Draft 2  
**Location:** Cairo Museum — Lower Archive  
**Time:** Morning after Level 01  
**Approved ending question:** “Who wanted this king to be forgotten?”

## Production rules

- Crate 09 remains sealed. No opening, contents reveal, or damage.
- Nour scans only the exterior of Crate 09.
- The final scan produces exactly **one isolated knock**. No three-knock rhythm here.
- Stone Recall's vision must feel incomplete or potentially unreliable. Do not reveal the full Kareem deception.
- No mummy or supernatural enemy appears physically in this level.
- The Keeper Flame Statue is a checkpoint, not a story character.
- The player must spend most of the level actively playing—not watching long cinematics.

## Sequence 01 — Opening graphic novel

**Target duration:** 20–30 seconds  
**Panels:** 4  
**Player control:** Locked briefly; returns immediately after the fourth panel.

### Panel 01 — A sealed delivery

**Visual:** Exterior of the Cairo Museum in the morning. A museum service vehicle is parked near a restricted entrance. Crate 09 is secured inside a transport frame. Jashu stands beside it, tired from the previous night's operation.

**Narrator:**  
“By morning, the box had reached Cairo. The job was supposed to end here.”

**SFX:** Distant traffic, birds, vehicle engine.

### Panel 02 — The engineer

**Visual:** Nour approaches with a scanner case and identification badge. She studies the transport frame before looking at Jashu.

**Nour:**  
“You're the one who brought it in?”

**Jashu:**  
“Depends who's asking.”

**Nour:**  
“Nour. Field engineering. I'm responsible for the scan.”

### Panel 03 — One condition

**Visual:** Nour examines the sealed exterior. Jashu watches her carefully.

**Nour:**  
“I was told not to open it. Not even to loosen the outer seal.”

**Jashu:**  
“Good. That's the only instruction I was given.”

**Nour:**  
“Then let's find out what it is without breaking that rule.”

### Panel 04 — Below the museum

**Visual:** A heavy service lift descends into the lower archive. Beyond its metal gate, a dark corridor reveals rows of damaged statues.

**Narrator:**  
“Beneath the museum, someone had tried to erase a king from history. The records were incomplete. The statues were worse.”

**Transition:** Cut to gameplay. Player control enabled.

## Sequence 02 — Restore the lower archive lift

**Gameplay purpose:** Teach the player to inspect the environment and operate a physical mechanism.

**Objective displayed:** `RESTORE POWER TO THE LOWER ARCHIVE`

1. Jashu enters the maintenance room.
2. The lower archive lift is inactive.
3. The player follows the power cable to a damaged control junction.
4. A nearby lever is blocked by a fallen metal frame.
5. The player moves through the maintenance area, clears the obstruction, and pulls the lever.
6. The mechanism visibly engages. The lift powers up and its counterweight begins moving.

**Jashu:**  
“Someone shut this down in a hurry.”

**Nour over radio:**  
“Can you get it running?”

**Jashu:**  
“I'm working on it.”

**SFX:** Metal frame scraping, lever clank, electrical hum, lift motor starting.

**Gameplay requirement:** The lever must cause a visible world change. Do not use a simple text prompt that instantly opens the lift.

## Sequence 03 — The Hall of Erased Faces

**Gameplay purpose:** Exploration, environmental storytelling and the first major discovery.

**Objective displayed:** `SEARCH THE HALL OF ERASED FACES`

The lift opens into a large underground gallery. The walls hold damaged royal records. Several statues have had their faces deliberately destroyed. Name plates have been chiselled away.

The player can explore the gallery, inspect clues, collect coins and discover the route forward.

**Optional inspection — Damaged statue**

**Jashu:**  
“That's not weather damage. Someone did this deliberately.”

**Optional inspection — Empty name plate**

**Jashu:**  
“They didn't just remove a face. They removed the name.”

**Nour over radio:**  
“Can you read anything?”

**Jashu:**  
“Not yet. But somebody wanted this person forgotten.”

**Gameplay requirements:**
- Main route contains a visible coin trail.
- Optional elevated route contains additional coins and a collectible cache.
- Use authored climbable ledges for ledge-grip, hanging, shimmying and pull-up.
- Preserve the existing wall-running mechanic.
- Chains must have clear anchor points and readable traversal paths.
- Do not make every wall climbable.

## Sequence 04 — Stone Recall

**Trigger:** The player reaches a damaged royal relief showing a crowned figure.

**Objective displayed:** `EXAMINE THE ROYAL RELIEF`

Jashu touches the stone. The environment shifts into a brief Stone Recall vision.

### Mid-level comic sequence — The incomplete memory

**Target duration:** 10–15 seconds  
**Panels:** 2

**Panel 01 — A crowned figure**

**Visual:** A fragmented ancient scene. A crowned king stands before a group of indistinct figures. Their faces are obscured by darkness and broken visual fragments.

**Audio:** Low rumble, distant indistinct voices.

**Jashu (quietly):**  
“I've seen this place…”

### Panel 02 — The broken image

**Visual:** The king's image fractures. The figures disappear. The relief returns, but one section is now visibly cracked.

**Whisper / distorted memory audio:**  
“Remember…”

**Jashu:**  
“No. That wasn't the whole memory.”

**Gameplay resumes.**

**Important direction:** The vision must not confirm who betrayed the king or reveal the Kareem twist. The player should question the memory without knowing the truth.

**Nour over radio:**  
“Jashu? Your signal dropped. What happened?”

**Jashu:**  
“I touched the carving. Something came back.”

**Nour:**  
“What did you see?”

**Jashu:**  
“I'm not sure. That's the problem.”

## Sequence 05 — The three-symbol puzzle

**Objective displayed:** `FIND A WAY THROUGH THE SEALED WALL`

The player reaches a stone mechanism with three movable symbols:

1. Crown
2. Chisel
3. Empty face

Environmental clues around the room suggest the sequence:

**Crown → Chisel → Empty Face**

The player must inspect the surrounding reliefs and operate the three controls in the correct order.

**Puzzle feedback:**
- Correct symbol: a short mechanical click and a small visual response.
- Incorrect symbol: a low stone reset sound; the mechanism returns to its starting state.
- Correct full sequence: internal gears rotate, stone locks retract and the hidden wall opens.

**Jashu:**  
“Crown… chisel… then nothing.”

**Nour:**  
“An empty face?”

**Jashu:**  
“Maybe that was the point.”

**SFX:** Stone clicks, gear rotation, heavy wall movement.

**Reward:** Coin cache behind the opened wall.

## Sequence 06 — Keeper Flame checkpoint

**Objective displayed:** `LIGHT THE KEEPER FLAME`

The player enters a safe alcove containing a Keeper Flame Statue. The statue holds an unlit fire bowl in each hand. A marked ignition point is visible on its chest.

**Interaction options:**
- Shoot the marked chest ignition point.
- Melee-strike either hand-held fire bowl.

Either valid action ignites both bowls. The statue remains lit permanently for the rest of the level.

**Visual response:** Both flames ignite together. Warm light spreads across the alcove. Embers rise.

**UI message:**  
`CHECKPOINT ACTIVATED`

**SFX:** Ignition burst, low stone resonance, soft flame ambience.

**Checkpoint rule:** Save the player's progress at this safe point. Do not place enemies or active traps inside the checkpoint alcove.

## Sequence 07 — The broken archive route

**Objective displayed:** `REACH THE LOWER PASSAGE`

The route forward contains pop-up spike traps and an unstable floor.

### Trap section A — Pop-up spikes

- Floor markings and subtle mechanical sounds warn the player.
- Spikes activate in readable patterns.
- The player must time movement and jumps.
- A failed attempt returns the player to the last safe checkpoint.

### Trap section B — Unstable floor

The player enters an old stone walkway. Cracks spread beneath Jashu's feet.

**Jashu:**  
“That's not going to hold!”

The floor begins collapsing behind the player.

**Gameplay:**
1. Sprint across the failing walkway.
2. Jump across the first broken section.
3. Catch the marked ledge on the far side.
4. Shimmy to the safe section.
5. Pull up onto the platform.
6. Transfer to a chain and swing across the final gap.

**Nour over radio:**  
“Your movement sensors are spiking. What are you standing on?”

**Jashu:**  
“Something that used to be a floor!”

**SFX:** Cracking stone, falling debris, chain strain, heavy landing.

**Fairness requirements:**
- Show cracks before collapse.
- Give the player enough time to react.
- Do not make a required jump depend on invisible collision.
- The retry must be quick and return the player to a fair position.

## Sequence 08 — Intruders in the archive

**Objective displayed:** `DEFEAT THE INTRUDERS`

Jashu enters a storage chamber. Two or more unnamed human intruders are searching through archive equipment. They notice him.

**Intruder:**  
“Stop! You're not supposed to be down here!”

**Jashu:**  
“Funny. I was about to say the same thing.”

**Gameplay encounter:**
- Use the existing human enemy AI and combat system.
- Include melee combat and a firearm threat where supported by the existing design.
- Give the player room to dodge, counter and use the environment.
- Do not introduce a named villain or supernatural enemy.
- Place a coin reward in the encounter area, with an optional risky pickup.

After the encounter, the player can inspect the intruders' abandoned equipment.

**Jashu:**  
“They weren't looking for museum records.”

**Nour:**  
“Then what were they looking for?”

**Jashu:**  
“I don't know. But they knew someone was coming.”

## Sequence 09 — The final exterior scan

**Objective displayed:** `RETURN TO CRATE 09`

Jashu returns to the secure storage area. Nour is beside Crate 09 with her scanner.

**Nour:**  
“I've finished the exterior scan. The outer surface is giving me readings I can't match to any known material.”

**Jashu:**  
“Can you identify what's inside?”

**Nour:**  
“No. And I'm not opening it.”

She moves the scanner around the sealed exterior. The readings briefly fluctuate.

**SFX:** Scanner hum, electronic interference.

**One isolated knock.**

Both characters stop.

**Nour:**  
“Did you hear that?”

**Jashu:**  
“Yes.”

**Nour:**  
“It came from inside.”

**Jashu:**  
“Finish the scan. Then we secure it.”

**Important sound rule:** This is exactly one isolated knock. Do not add a second knock, a third knock or a repeated rhythm. Do not show the contents of the crate.

## Sequence 10 — Ending graphic novel

**Target duration:** 15–25 seconds  
**Panels:** 3

### Panel 01 — The erased king

**Visual:** Jashu stands in front of a photograph of the damaged royal statue. Its empty name plate is visible.

**Narrator:**  
“The museum held thousands of names. But someone had made sure this one disappeared.”

### Panel 02 — The sealed box

**Visual:** Crate 09 is secured behind a restricted storage barrier. Nour checks the scan results while Jashu watches the sealed door.

**Nour:**  
“Whatever this is, somebody went to a lot of trouble to hide it.”

**Jashu:**  
“Then somebody is afraid of what we'll find.”

### Panel 03 — The unanswered question

**Visual:** Close-up of the damaged stone face. The empty name plate fills the frame. Fade to black.

**Narrator:**  
“The king was gone. His name was gone. But the truth had not disappeared.”

**Final question on screen:**

**“Who wanted this king to be forgotten?”**

**Transition:** Level completion screen.

## Level completion and reward rules

- Award coins for the main route, optional exploration, puzzle completion and combat.
- Give additional rewards for optional caches and the elevated traversal route.
- Do not require collecting every coin to finish the level.
- Save the Keeper Flame checkpoint state.
- Preserve player upgrades and currency across level transitions.
- Do not reset or duplicate the existing persistent currency.
- Level completion must follow the ending sequence, not trigger immediately after the final scan interaction.

## Production checklist

- [ ] Opening comic has four panels and returns control quickly.
- [ ] Lower archive lift uses a physical lever and visible mechanism.
- [ ] Hall of Erased Faces contains meaningful environmental clues.
- [ ] Stone Recall is incomplete and does not reveal the Kareem twist.
- [ ] Three-symbol puzzle has readable clues, feedback and reset.
- [ ] Keeper Flame Statue supports both approved activation methods.
- [ ] Both flames ignite and the checkpoint persists.
- [ ] Pop-up spikes are telegraphed and fair.
- [ ] Unstable floor has a playable sprint-and-traversal sequence.
- [ ] Ledge grip, chains and existing wall-running are preserved.
- [ ] Human intruder encounter uses existing combat systems.
- [ ] Crate 09 stays sealed and is scanned externally only.
- [ ] Exactly one isolated knock occurs during the final scan.
- [ ] Ending comic displays the exact approved final question.
- [ ] Coins and upgrades persist correctly.
- [ ] No changes are made to protected `data/levels/s1_l02.json` without separate permission.

**Production status:** Screenplay Draft 1 approved by the user. The screenplay is approved as a story/production document; no implementation, testing, final artwork or audio is claimed complete.

