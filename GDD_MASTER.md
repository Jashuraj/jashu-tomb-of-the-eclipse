# JASHU: TOMB OF THE ECLIPSE — GDD Master (Single Source of Truth)

## Locked Public Branding & Technical Config (Spoiler-Free)

- **Main Game Title:** `JASHU: TOMB OF THE ECLIPSE`
- **Season 1 (Levels 1–20) Public Title:** *The Second Crown*
- **Season 2 (Levels 21–40) Public Title:** *Forty-Seven Days* *(private dev arc note only: do NOT show "The Substitute King" in any menu, title screen, store listing, or UI)*
- **Season 3 (Levels 41–60) Public Title:** *Twelve Hours of Silence*
- **Godot Project Name:** `Jashu: Tomb of the Eclipse`
- **Android Package ID:** `com.jashuraj.tomboftheeclipse`
- **Web Export Title:** `Jashu: Tomb of the Eclipse — Play Free`
- **Title Screen Tagline (Optional):** *"Forty-seven days to break the curse."*
- **Engine Target:** Godot 4.7.2 (`gl_compatibility` / OpenGL 3.3 / WebGL2)

---

JASHU: TOMB OF THE ECLIPSE — Complete 3-Season Game Design Bible, Visual & HUD Spec, and Antigravity Build Manual
To turn a basic reincarnation-revenge plot into a gripping three-season saga—and beat any rival draft, including a competing Fabel 5.5 pitch—this locked 60-level game bible blends real ancient palace coups, real memory psychology, and four fresh playable powers built from untouched physics, building engineering, and brain science. Every part of the story uses simple, sharp English words so players follow every clue easily while uncovering twists they will remember for years. No public record or benchmark exists for "Fabel 5.5," so this design aims to outsmart every rival by beating the toughest standards set by top psychological thrillers, ruin-hunting adventures, and 2.5D action-horror games.
The twist that lifts Jashu far above a basic "betrayed king" story comes straight from two real ancient events: Egypt's Harem Conspiracy against Pharaoh Ramesses III and ancient Mesopotamia's Substitute King Ritual. Jashu's core premise stays 100% intact: he truly was crowned king in his past life under the royal throne name Nesu-Nakht ("Victorious King"—the Ancient Egyptian equivalent of Jashwanth Raj), sat on the throne, was stabbed in the back by people he trusted, and has now been reborn as the exact same trap closes in again. What shocks the player—and stays hidden in plain sight from Level 1 until Season 2's ending—is why he was crowned in the first place. Over 3,000 years ago, when an eclipse warned that the real king would die, palace priests dragged a poor street prisoner off the road, dressed him in royal gold, mocked him with the title Nesu-Nakht, married him to a captive girl, pinned the death omens to his robes, let him rule for 47 days, and cut his throat while the real king hid safely inside the palace dressed as "the farmer". Today, that same ancient ruler is still hiding in plain sight inside Jashu's own camp, using Jashu's trauma-blocked memory to walk him right back onto the altar.en.wikipedia.org+ 8
Across three connected seasons of 20 levels each (60 levels total, with zero filler), Jashu—the sole Indian character, working as an independent ruin scout in Egypt alongside an all-Egyptian cast—runs along walls, rebuilds crime scenes in his mind, hunts hidden tomb treasure, fights smugglers, cultists, mummies, and cursed pyramid beasts with a meteoric-iron sword and custom-crafted guns, and masters four original science-based powers: Stone Recall, Weight Shift, Self-Blind, and Cold Weld. This document serves as the single source of truth for both you (generating sprites and music) and Google Antigravity IDE (writing all code and Godot 4.7 scenes for a Dell Latitude 5490 targeting Android APK, Web HTML5, and Windows EXE).jashwanth-raj.github.io+ 4
1. Deep Research Across Top Movies, Series, Books, and Games
A great 60-level story does not guess what keeps players hooked. Studying the highest-rated works across psychological horror, treasure hunting, serialized mystery, and 2.5D action shows what works—and reveals the exact traps that ruin ambitious games.
Genre Pillar
Top Works Studied
Craft Rule Built Into Jashu
Famous Trap We Avoid
Psychological Horror & Mind Twists
Silent Hill 2, Memento, The Sixth Sense, The Prestige, Oldboy, Signalis, SOMAlinode6.cs.luc.edu+ 4
Build twists like The Prestige's three-part magic trick (Pledge, Turn, Prestige) and The Sixth Sense's fair clues: hide real facts in plain sight so looking back feels earned. Tie monsters directly to guilt and memory loss.scriptmag.com+ 6
Shutter Island's random false leads that cannot be traced back to the real truth. Every clue in Jashu has a normal surface meaning and a real secret underneath.moviesupclose.com+ 2
3-Season Serialized Mystery
Dark, Severance, The First Fifteen Lives of Harry August, The 7½ Deaths of Evelyn Hardcastleen.wikipedia.org+ 4
Lock all three seasons and the final answer before Level 1, just as Dark planned its full three-season knot up front. Give rebirth strict rules and rival factions who remember past lives.reddit.com+ 2
Lost's piling up of loose mysteries that later seasons struggle to untangle. Every question opened in Season 1 pays off cleanly by Season 3.reddit.com+ 2
Treasure Hunting & Tomb Horror
Raiders of the Lost Ark, The Mummy (1999), Tomb Raider, Prince of Persia: Sands of Time, Grave Robbers' Chronicles, The Descent, As Above, So Below, House of Leavesyoutube.com+ 5
Mix fast ruin-raiding adventure with tight underground fear ("we dug up something that should stay buried"). Use reversed, shifting architecture (House of Leaves, As Above, So Below) as living horror spaces.reddit.com+ 4
Tired mummy-chase clichés and boring brown stone tunnels. All 12 biomes use real, overlooked sites: bent pyramids, turquoise mines, sunken sea temples, and flooded Nubian shafts.en.wikipedia.org+ 3
Mind-Scene Evidence Replays
Return of the Obra Dinn, The Vanishing of Ethan Carter, Batman: Arkham Origins, Alan Wake 2en.wikipedia.org+ 3
Combine Arkham Origins' 3D crime-scene rewind with Ethan Carter's hands-on object fixing and Obra Dinn's real player deduction.gamersheroes.com+ 5
Alan Wake 2's overly scripted Mind Place, where profiling feels automatic and players cannot test their own logic. Jashu's replays ask the player to catch lies.parallelsuns.com+ 2
2.5D Action, Parkour, Guns & Swords
Prince of Persia: The Lost Crown, Nine Sols, Sekiro, Bloodborne, Metroid Dread, Shadow Complex, Katana Zero, My Friend Pedropcgamer.com+ 5
Mix Sekiro and Nine Sols sword parries and balance breaks with Bloodborne gun interrupts on red unblockable hits and Shadow Complex / Metroid Dread 360° aiming into background depth planes.reddit.com+ 5
Stiff "one right button only" fights or dull giant health bars. Bosses are multi-phase skill tests (Vahram, Eigong) mixed with mind-bending tricks (Psycho Mantis, Eternal Darkness, Scarecrow).gamedeveloper.com+ 5
Gun Crafting vs. Horror Fear
Dead Space 3, Metro Exodus, Amnesia: The Bunker, Spec Ops: The Line9thimpact.com+ 3
Use Dead Space 3's part-by-part gun building, Metro Exodus's tight scavenging, and horror's "Inverted-U" rhythm—switching between intense danger and quiet relief.g2a.com+ 3
Dead Space 3's famous flaw: overpowered crafted guns killed the fear and made players eager to fight monsters. Here, every strong gun part carries a clear noise, weight, or reload downside.reddit.com+ 1
more_horiz
Why Simple English Makes a Deeper Story
Simple words never mean a simple plot. To make every spoken line, clue note, and boss taunt hit hard without confusing players, this story bible follows three proven writing laws:
1.
George Orwell's Six Plain-English Rules (Politics and the English Language, 1946): Skip tired clichés; pick a short word over a long one; cut every word you do not need; use active verbs ("Tariq hid the seal," not "the seal was hidden"); choose everyday English over heavy jargon whenever possible; and break any rule rather than write an ugly sentence.orwellfoundation.com+ 1
2.
Ernest Hemingway's Iceberg Rule: Show only the sharp tip above water through short lines, hands, and physical objects, while leaving the deep pain unspoken underneath so players feel the truth instead of sitting through long speeches.ghostwritingsquad.com+ 1
3.
Brandon Sanderson's Magic Laws and the Rule of Three: Every power must follow clear rules so wins feel fair (First Law); limits, costs, and weaknesses matter more than raw power (Second Law); grow four linked powers deeply across 60 levels instead of dumping in twenty random skills (Third Law); and keep the feeling of awe alive (Zeroth Law). Every major twist uses the Rule of Three: Plant the clue casually, Remind the player in a new setting, and trigger the Payoff inside gameplay.brandonsanderson.com+ 4
2. The Locked Three-Season Story Bible [DEV-ONLY SPOILERS]: Tomb of the Eclipse
Real History and Real Psychology Driving the Plot
Instead of generic fantasy curses, every betrayal, artifact, and nightmare in Jashu's world grows out of four real historical and scientific foundations:
The Harem Conspiracy (Ancient Egypt, 1155 BC): Pharaoh Ramesses III was murdered in a palace coup run by his second wife Tiye, her son Pentawer, chamber chief Pebekkamen, royal cupbearers, treasury heads, army officers, and priests. A 2012 BMJ forensic CT and DNA study confirmed Ramesses III's throat was cut—described in a documentary featuring study co-author Albert Zink as a 7 cm wound—and linked his DNA to "Unknown Man E," a young royal male buried unembalmed in an impure goatskin inside an unmarked coffin. Court scribes erased the traitors' real names across three trials (sentencing 38 people to death) and gave them cursed names like "Evil in Thebes" and "Ra Hates Him".en.wikipedia.org+ 3
The Substitute King Ritual (Ancient Mesopotamia): Whenever a solar or lunar eclipse warned that a king would die, court scholars told the real king to strip off his royal robes, hide inside the palace under the title "the peasant" or "the farmer," and keep running the kingdom in secret. Meanwhile, the chief exorcist grabbed a prisoner, criminal, or laborer, dressed him in royal robes, paired him with a young woman as his "queen," stitched the written death omens onto his clothes before the sun god Shamash, and handed him a small evil-bearing doll for the underworld. After holding court for 3 to 100 days (real recorded reigns lasted 47, 20, 7, or 3 days), the substitute king and queen were put to death—by heavy sleeping drugs or violence—and buried in a royal tomb so the real king could wash clean and take back his throne. History even gives us our grand finale twist: around 1860–1837 BC, King Erra-imitti of Isin died suddenly while eating hot porridge, leaving his gardener substitute Illil-bani permanently on the throne.en.wikipedia.org
The Five Parts of the Soul, Heart Scarabs, and Curse Figurines: Ancient Egyptians divided the soul into five linked pieces: Ren (your true name—you live while it is spoken, and erasing it destroys your spirit), Sheut (your black shadow backup), Ib (your heart, weighed against Truth), Ka (your life spark), and Ba (your unique spirit). Royals wore Heart Scarabs carved with Spell 30B ("O my heart... do not stand up as a witness against me") to stop their own hearts from giving away dark secrets. Priests also wrote enemies' names on clay figurines and bowls (Execration Texts, such as those found at Saqqara from c. 1800 BCE) and smashed them to break their foes.simple.wikipedia.org+ 6
Betrayal Blindness, Blame-Flipping, and Hidden Memory: Psychologist Dr. Jennifer Freyd's Betrayal Trauma Theory shows that when someone you rely on for safety harms you, your brain can block out the painful memory (Betrayal Blindness) so you can stay attached and survive. Guilty abusers also use DARVO—a blame-flipping tactic where the real wrongdoer pretends to be the victim and attacks the accuser's honesty. Meanwhile, Cryptomnesia—a memory mix-up studied by psychiatrist Théodore Flournoy and Carl Jung—makes a forgotten old memory pop back up disguised as a brand-new original thought.dynamic.uoregon.edu+ 4
Jashu's Ancient Egyptian Flashback Name
In all past-life visions, carved cartouches, and temple whispers, Jashu's crowned past self is called Nesu-Nakht (pronounced: NEH-soo NAHKT)—directly translating Jashwanth Raj ("Victorious King") into Middle Egyptian: nswt ("king") + nakht ("victorious / strong"). In the flashback timeline, the priests carve Nesu-Nakht onto a doomed prisoner's Substitute Crown as a bitter joke before planning to kill him at sunset. Across 60 levels, Jashu turns their mockery into truth by breaking the curse for good.siamcostumes.com+ 2
The Core Cast (Only Jashu Is Indian; All Supporting Cast Are Egyptian)
Every Egyptian character's modern name hides a quiet clue about their real nature right from Level 1:moonboon.com+ 3
Present Name
Origin & Name Meaning Clue
What They Look Like at Level 1
Who They Were 3,000+ Years Ago
Hidden Secret & Story Arc
Jashu
Indian (sole Indian character; "Jashwanth Raj" echoed in Nesu-Nakht).
Sharp 24-year-old Indian ruin scout and gear builder raised in Egypt after a dig collapse killed his parents.
Nesu-Nakht ("Victorious King") — the 47-Day Substitute King pulled from prison and killed at the eclipse.
Suffers from Betrayal Blindness and Cryptomnesia: his own mind hides his peasant birth-name so he keeps chasing the crown. Must break the cycle instead of dying in it again.
Dr. Tariq
Egyptian ("morning star / night visitor").moonboon.com+ 1
Warm older Cairo museum historian, mentor, and father figure who funds Jashu's relic hunts.
Chief Scribe Pebek, who pulled Nesu-Nakht from jail, crowned him, and signed his death order.
Loves Jashu like a real son in this life, yet hides the truth out of fear and shame. Looks like a saint in Season 1, a traitor in Season 2, and dies saving Jashu's mind at Level 40.
Nour
Egyptian ("light" — cuts through dark tombs and Sokar's maze).moonboon.com+ 1
Smart Egyptian field engineer and code-breaker who refuses to believe in "magic curses."
Tiyen, the captive girl forced to play the Substitute Queen beside Nesu-Nakht—and killed beside him.
Slowly recalls dying next to Jashu. Refuses to be a helpless sacrifice twice; builds the sound counters Jashu needs to win Season 3.
Kareem
Egyptian ("generous, noble" — ironic clue he is actually loyal).moonboon.com+ 1
Tough Egyptian relic hunter leading the Iron Wing crew; looks like Season 1's main villain.
Captain Binem, the loyal guard who tried to save Nesu-Nakht and had his name smashed on clay.
Framed by Dr. Tariq's lies in Season 1. Becomes Jashu's scarred, gritty ally in Season 2—showing how easy it is to mistake a savior for an enemy.
Old Khaled
Egyptian ("eternal" — hides the Season 3 twist in plain sight!).moonboon.com+ 1
Quiet, limping 60-year-old Egyptian camp cook and bag porter who brews tea from Level 1.
The Real King Senet ("The Farmer"), who never died in the first eclipse and steals fresh bodies every cycle.
The hidden mastermind! Just like real Assyrian kings who hid as "the farmer" while a decoy sat on the throne, Khaled hides as the humblest man in camp until Season 3.en.wikipedia.org
Captain Rashid
Egyptian ("rightly guided" — misled into serving the wrong side).scribd.com
Elite mercenary leader hired to guard the Sinai ridges (Boss 3, Level 15).
Modern ex-student of Dr. Tariq.
Whispers "Count how many days until the eclipse" as he falls—the first loud warning that Dr. Tariq is lying.
more_horiz
Notice why this three-season curve solves the biggest weakness of long story games. Most games spend their one good twist in Act 1, turning the rest of the game into a long chase. Here, every 20-level season delivers a major reveal that reshapes the whole world while keeping the plot simple to follow:studiobinder.com
Season 1: The Second Crown (Levels 1–20) — The Pledge and The Turn
The game opens on a rainy night at Alexandria Harbor Docks when a smuggled Egyptian crate cracks open during a dock fight. The moment Jashu grabs a dark iron dagger inside, a sharp flash hits his mind: a golden throne room, a dark eclipsed sun outside, a whispered title ("Nesu-Nakht..."), and a blade crossing his throat. His trusted mentor Dr. Tariq calmly gives Jashu a simple answer: Jashu is the reborn soul of King Nesu-Nakht, killed over 3,000 years ago during an eclipse coup, and ruthless relic dealer Kareem is racing to gather the four shards of the Heart Scarab to repeat the killing before the next solar eclipse in 47 days. With engineer Nour and quiet camp cook Old Khaled, Jashu runs a fast modern-to-ancient hunt across Cairo's museum vaults, rainy metro viaducts, a Nile cargo freighter, Dahshur's Bent and Red Pyramids (entering his first pyramid in Level 5), Aswan's rose granite quarry, and Sinai's high turquoise mines at Serabit el-Khadim.
Levels 1–16 keep the enemies grounded—smugglers, mercenaries, cultists, and ancient mechanical traps—while dropping eerie signs of waking dead (claw marks inside sealed coffins, torn linen strips). Then, across the final four levels of Season 1 (Levels 17–20), taking Scarab Shard #3 breaks an ancient ward and wakes the real mummies (Linen Husks, Tomb Crawlers, Scarab Mimics, and Khopesh Guardians), slamming the game into true pyramid horror. At Level 20, Jashu defeats Kareem inside Hathor's mountain cave shrine and hits the ancient Oath Stone with Stone Recall. The rock replays the real past ambush: Kareem's past self fought to save Nesu-Nakht, while Dr. Tariq's past self read the death decree and drugged Jashu's wine. Before Jashu can react, Dr. Tariq blasts the mummy-filled cave roof shut, steals the Scarab shards, and disappears.
Season 2: Forty-Seven Days (Levels 21–40) [DEV-ONLY SPOILER ARC: Substitute King] — The Prestige
Betrayed by the mentor he loved like a father, Jashu teams up with a battered, angry Kareem and a shaken Nour to chase Dr. Tariq through the sunken sea temples of Thonis-Heracleion, the flooded royal shafts of Nuri and El-Kurru, the wall murals of Jebel Barkal, and the storm-swept pyramids of Meroë in ancient Kush. Now the game shifts deeply into tense psychological survival horror packed with Drowned Husks, Canopic Stalkers, and shifting hallways. As Jashu nears the real past, his own Betrayal Blindness pushes back hard: his mind replays start lying to him, dead kings speak Nesu-Nakht backward, and a silent shadow-double copying Jashu's own weapons stalks him through flooded tombs.en.wikipedia.org+ 5
At Level 40, inside a secret modern lab bolted directly beneath an ancient pyramid's relieving chambers, Jashu defeats Dr. Tariq—who refuses to strike to kill and instead presses Jashu's bare palm onto the Unaltered Tablet of the Eclipse. Jashu's mind finally stops protecting him with lies. He sees the awful truth: King Senet never died. When the eclipse omen hit, Senet took off his crown and hid as "the farmer". Scribe Tariq dragged starving street prisoner Jashu from a dungeon, washed him, put gold robes on him, mocked him with the crown name Nesu-Nakht, paired him with captive girl Nour, pinned the death tablets onto his clothes, let him live as king for 47 days, and cut his throat at sunset so the real king could step back onto the throne. Worse, Senet's cult built a stone sound-trap to bind Jashu's Ren (true name) so every few generations, his reborn soul gets tricked into thinking he is the king—carrying the relics right back to the altar. Before Tariq can say one more name, a silenced bullet kills him from the dark. The killer walks out holding a plain camp tea mug: Old Khaled.en.wikipedia.org+ 1
Season 3: The Twelve Hours of Silence (Levels 41–60) — The Reversal
Khaled—the real King Senet, kept alive across centuries by pushing the eclipse death omen onto reborn Substitutes and stealing fresh bodies—takes Nour down to act as the Substitute Queen inside The Hidden Chamber, a deep underground complex built along the Amduat's Twelve Hours of the Night. Khaled thinks he has Jashu trapped: stay away and let Nour die, or walk down all twelve gates carrying the Heart Scarab and finish the curse yourself.en.wikipedia.org+ 1
Jashu descends anyway—not as a tricked pawn, and not out of blind rage, but with full mastery of all four powers. Across Levels 41–59, Jashu fights through flooded underworld canals, pitch-black sound-only sand mazes where sight fails completely, midnight burial halls filled with royal mummies, and roaring fire pits. At Level 60 (Hour 12: The Dawn Gate), inside a deep granite chamber built around the Great Pyramid's real 2.3 Hz earth-hum, Jashu pulls off the historical Illil-bani Reversal. Instead of fighting Khaled for a cursed golden crown, Jashu shakes the chamber off its resonance frequency, Cold-Welds the death-omen seal onto Khaled's own royal ring, and speaks his own real orphan birth name aloud—shattering the name-erasure curse forever.en.wikipedia.org+ 6
Season 3 ends with two fair, earned endings tied to how well players uncovered the hidden truth across all 60 levels:
Ending A — The Broken Crown (Standard Ending): Jashu kills Khaled inside the falling Dawn Gate, saves Nour, and buries the Hidden Chamber for good. The curse ends, though the ghosts of his stolen past never fully fade.
Ending B — The Gardener's Dawn (True Ending, unlocked by breaking every Betrayal Blindness Mind Lie): Jashu spares Khaled's stolen host body, breaks the ancient soul-link cleanly with Self-Blind and Ring Lock, and walks into sunrise with Nour and Kareem—choosing a free ordinary name over a poisoned throne, just like the gardener Illil-bani who outlived the king who used him.en.wikipedia.org
Master Clue Continuity Ledger (Fair Play From Level 1 to Level 60)
Because you will lock this story and never rewrite it mid-production, every major twist obeys the Rule of Three:ghostwritingsquad.com+ 1
Twist
Early Plant (Normal Surface Meaning)
Mid-Story Reminder (Cracks Appear)
Final Playable Payoff
Dr. Tariq Framed Kareem (S1 Turn)
L2: Dr. Tariq shows Jashu a translated report blaming Kareem's emblem on a museum dagger; Jashu believes his mentor without testing the stone.
L11: In Aswan Quarry, Kareem shoots a falling stone block away from Jashu instead of shooting Jashu, yelling, "Stop reading Tariq's lies!"
L20: Stone Recall on Sinai's Oath Stone plays the real ancient fight: Kareem's past self shielded Nesu-Nakht while Tariq's past self drugged the wine cup.
Jashu (Nesu-Nakht) Was the Substitute King (S2 Prestige)
L1 & L6: Every King Senet statue has its face chiseled off; the coffin in Dahshur holds raw goatskin wrappings and a tiny clay doll—Tariq calls it "old royal magic".en.wikipedia.org+ 1
L24 & L31: In sunken Heracleion, Heart Scarab Spell 30B is carved backward; at Jebel Barkal, an old scroll records a strange "47-day reign of Nesu-Nakht" before an eclipse.vedajyoti.org+ 1
L40: Jashu shatters his own Betrayal Blindness replay and sees himself dragged from a dirt cell in chains, washed, mocked as Nesu-Nakht, and given a crown too wide for his head.
Nour Was the Substitute Queen (S2–S3)
L3: Nour refuses gold wrist cuffs, joking that metal bands on her wrists make her feel "tied up."
L27: Inside Nuri's flooded tomb, a second unmarked wooden casket sits beside the goatskin coffin—matching Nour's exact height and wrist-scar line.
L48: Nour gets her full memory flash in Sokar's Dark Maze, recognizing the quiet song she hummed while waiting beside Nesu-Nakht for sunset.
Old Khaled Is the Real King Senet (S3 Master Twist)
L1, L8, L16: Humble camp cook Old Khaled ("eternal") keeps calling himself "just the farmer" and refuses to touch relics bare-handed—blaming "stiff fingers".en.wikipedia.org+ 1
L29 & L36: Khaled's tin tea mug leaves rings inside a locked room nobody else entered; black-site lab cameras skip over his face automatically.
L40 & L58: Khaled drops the limp, shoots Dr. Tariq, and twists open his wooden walking cane to reveal the real King's gold seal ring.
more_horiz
3. Four Original Real-Science Powers (Checked Against Fiction and Superpower Wikis)
Online superpower wikis catalog thousands of broad ideas—time freeze, shadow warps, telekinesis, fire/water/blood control, mind reading, and even rare niche fan concepts like Saccadic Motion (moving while an enemy blinks, seen in Kenganverse and SCP-372) or a minor manga villain named Chladni who causes sound hallucinations in Marriagetoxin.powerlisting.fandom.com+ 4
No major game, film, book, or superpower list reviewed in our research turns these four exact real-world physics, building-engineering, metal-science, and brain-science mechanisms into a connected 2.5D parkour, combat, gun-crafting, and detective toolkit. Following Brandon Sanderson's Second Law, every single power has a strict physical limit and a real danger enemies can exploit against Jashu.brandonsanderson.com+ 1
How the Four Powers Play Across All 60 Levels
Power Name (Plain English)
Real Science Behind It
Unlocked
How You Use It in Parkour, Fights, Clues & Crafting
Hard Cost & Enemy Weakness
1. Stone Recall
The Kaiser Effect (stressed rock stays quiet under small loads, then fires sudden micro-crack sound waves the moment past peak pressure is exceeded) + Quartz Triboluminescence (orange light flashes when quartz cracks in the dark).en.wikipedia.org+ 2
Season 1, Level 2
Evidence & Treasure: Tap stone with your blade to light up glowing orange quartz scars showing hidden past violence, fake treasure walls, and Scarab Mimics inside chests. Combat: Push cracked walls or stone boss armor 1% past their stored stress to snap them cleanly. Parkour: Spot hidden hollow floor traps before stepping on them.
Water & Soft Siltstone Failure: Just like real rock studies show, wet stone and soft porous siltstone break or blur stress memory—leaving Jashu blind inside Season 2's flooded sea tombs! (In real labs, removed rock samples lose stress memory over time; in-game, sealed tomb stone under steady earth weight keeps older traces, while loose broken rocks fade.) Plus, the tap echoes and draws nearby stalkers.ascelibrary.org+ 2
2. Weight Shift
Building Load Paths (weight travels step by step—slab → beam → column → footing → soil; concrete and stone hold massive crushing loads yet snap at roughly 1/10th that force when stretched) + Photoelastic Stress Sight (seeing hidden force bands inside loaded parts).smstructuralconsultants.netlify.app+ 3
Season 1, Level 5
Wall-Running: See bright load lines inside walls and aim your own body weight sideways into vertical stone so you sprint across sheer walls, ceilings, or smooth pyramid faces. Combat: Shift a heavy ceiling slab's load through a boss's leg to buckle their guard, or flip a stone column from crushing force into stretching force so one gunshot snaps it.
Weight Cannot Disappear: You can never erase weight—only move it. Every ton pulled off one beam slams onto the next support you pick. Shift weight carelessly and you collapse your own ledge or block your exit.smstructuralconsultants.netlify.app+ 1
3. Self-Blind
Efference Copy & Corollary Discharge (when your brain moves an arm or speaks, it sends an internal copy to cancel self-made feel and sound so you can tell yourself from an outside threat) + Chronostasis (the "stopped-clock" time-freeze glitch after rapid eye shifts).pmc.ncbi.nlm.nih.gov+ 4
Season 2, Level 22
Combat & Stealth: Jam an enemy's self-signal for 2.5 seconds. Suddenly their brain thinks their own raised sword or gun arm is an attacker—making them flinch, block their own swing, or drop aim! Or trigger a Clock-Freeze Snap as a sniper shifts eyes across the room, freezing their sight on Jashu's old spot while he wall-runs past.
Horror Blowback: Overusing Self-Blind drains Lucidity and weakens Jashu's own brain filter—echoing real clinical speech-suppression findings. Suddenly Jashu's own footsteps, breathing, and gun clicks sound like an enemy stalking right behind him, feeding pure dread!pmc.ncbi.nlm.nih.gov+ 1
4. Cold Weld
Atomic Cold Welding (clean bare metal stripped of rust, oxide, and oil fuses solid atom-to-atom on simple contact with zero heat or melting—a real hazard in space engineering).reddit.com+ 1
Season 1, Level 8 (full combat use in S2)
Gun & Blade Crafting: Using Jashu's ancient sky-iron tool to strip surface oxide on contact, fuse modern gun parts and tomb alloys right in the field with no furnace! Combat: Slap bare steel onto an enemy rifle bolt to weld it permanently jammed, pin a boss's heavy blade to a steel grate for 3 seconds, or fuse snapped bridge chains mid-leap.
Permanent Fusion: Cold-welded steel becomes one solid piece. You cannot casually unscrew a welded relic mod—prying it off breaks durability and costs rare scrap. Fails completely on painted, rusty, or oily metal until scraped clean!youtube.com
more_horiz
Season 3 Combined Power: Ring Lock (Deepening Instead of Adding Clutter)
Following Sanderson's Third Law, Season 3 does not throw in a random fifth superpower. Instead, Jashu combines his four skills using Chladni Nodal Lines (when a hard plate vibrates, loose sand bounces wildly off active zones and settles cleanly along dead-still geometric lines) and the Great Pyramid's real 2.3 Hz earth-hum. By striking granite with Stone Recall, anchoring weight along a still nodal line with Weight Shift, and Cold-Welding a sky-iron pin into the stone, Jashu creates a Ring Lock—splitting roaring shockwaves around a safe narrow strip while cracking Khaled's resonance engine apart.brandonsanderson.com+ 3
4. Core Gameplay Loops: Parkour, Mind Replays, Swords, and Gun Crafting
A 60-level game stays fun only when its core 10-second loop feels crisp every single minute. Every move connects directly to the next:cobble.games
1. 2.5D Wall-Running, Depth Lanes, and Real Ancient Sand Traps
Jashu runs along a sharp side-view 2.5D track (like Prince of Persia: The Lost Crown and Shadow Complex) built with two linked depth lanes—foreground and background—joined by stone arches, rafters, and tomb shafts.pcgamer.com+ 1
Wall-Runs & Wall-Kicks: Normal sprinting gives fast wall-scrambles and rhythmic wall-kicks. Holding Weight Shift bends Jashu's downward pull sideways into stone walls so he can run horizontally across huge gaps while shooting his pistol downward at enemies below.
Wet Sand Slides & Sand-Drain Traps: Real physics experiments published in Physical Review Letters (2014) found that dampening desert sand halves pulling friction compared to dry sand, whereas dry sand mounds collapse when tunneled. In gameplay, dry dunes slow Jashu down, while damp tomb ramps become high-speed slide-shooting parkour runs! Multi-stage sand-drain portcullises—inspired by Saite-era shaft tombs at Saqqara and Abusir—drop heavy limestone gates slowly into place, creating tense vertical escape races.iop.uva.nl+ 2
2. Mind-Room Evidence Reconstruction ("Witness Replay")
To beat both Arkham Origins' easy guided scans and Alan Wake 2's passive Mind Place, Jashu's crime-scene power plays as an active three-step detective puzzle inspired by The Vanishing of Ethan Carter and Return of the Obra Dinn:engadget.com+ 5
1.
Sweep the Room: Search the ruin, strike stone with Stone Recall to light up hidden wall impact marks, inspect shell casings or smashed clay shards, and move displaced props back to their real spots (just like returning the crank or pickaxe in Ethan Carter).steamcommunity.com
2.
Scrub the Ghost Replay: Shift right inside the live 2.5D room into a cool cyan-and-gold Mind Room with zero loading screen. Rewind and fast-forward translucent ghosts to trace bullet paths, ambush angles, and hidden doors.gamersheroes.com+ 1
3.
Break the Mind Lie (The Psychological Hook): Because of Betrayal Blindness, Jashu's own brain edits painful facts out of his mind replays. A friend's face blurs out, a poisoned cup turns into a lantern, or a loyal guard looks like an assassin. You must compare Jashu's ghost video against the physical Stone Recall wall marks (rock stress never lies!) and click the mismatch to shatter the false memory. Breaking Mind Lies unlocks hidden treasure vaults, refills Lucidity, weakens boss tricks, and unlocks True Ending B.dynamic.uoregon.edu+ 1
3. Meteoric Swords + 360° Gunplay ("Steel & Spark")
Jashu fights with a main-hand blade and an off-hand modular gun at the same time—blending Katana Zero's snap speed, Nine Sols' sharp parries, and Shadow Complex's background shooting:goombastomp.com+ 4
Sky-Iron Blade: Forged from real ancient meteorite metal—modeled on Tutankhamun's famous dagger, which a 2016 Meteoritics & Planetary Science study measured at roughly 11% nickel and 0.6% cobalt. Tap Sword/Parry right as an attack hits to throw sparks, fill the enemy's Balance Meter (Sekiro / Nine Sols style), and trigger a clean finisher. Landing three blade deflects charges Stone Recall for free.theguardian.com+ 4
360° Depth Aiming & Gun Parries: Aim smoothly in a full circle along the 2.5D plane and snap-aim onto snipers or stalkers standing in background balconies (Shadow Complex / Metroid Dread style). When a foe flashes Red Unblockable, swords fail—fire a split-second Bloodborne-style Gun Parry to stun them wide open.reddit.com+ 2
4. Cold-Weld Gun Crafting (Creative Building Without Killing Horror)
Dead Space 3 showed how fun part-by-part gun building can be—yet overpowered custom weapons erased horror tension. Jashu's Cold-Weld Forge pairs Dead Space 3's four-slot freedom with Metro Exodus's tight resource scarcity and strict survival-horror trade-offs:g2a.com+ 3
Crafting Slot
Scavenged Parts
Real Gameplay Change (Never Just "+5% Damage")
Built-In Horror Downside
1. Frame (Body)
Compact Pistol Frame; Heavy Double-Rail Frame; Folding Carbine Framedeadspace.fandom.com
Sets one-hand wall-run firing vs. heavy two-hand power and mod slots.
Heavy frames block shooting during wall-runs and cut jump reach by 20%.
2. Core (Engine)
Powder Bullet Core; Hand-Pump Air-Dart Core (Metro Tikhar style); Piezo-Quartz Rail Corepcgamer.com
Changes how shots work: loud bullets, silent steel air-darts, or bright quartz stun arcs.
Air cores need manual hand-pumping in the dark; Piezo cores glow bright orange, blowing stealth.
3. Barrel / Tip
Scatter Choke; Ricochet Bevel Tip; Stone-Piercer Pin; Acoustic Thumper
Changes bullet paths: bounce shots off granite walls, crack stone armor, or trigger distant Stone Recall traps.
Acoustic Thumpers alert every hunter in two rooms; Ricochet tips lose close-range stun power.
4. Ancient Relic Weld
Sky-Iron Serrated Edge; Electrum Strip; Heart-Scarab Counterweightvixra.org
Permanently Cold-Welds tomb alloy onto modern steel for parry-reloads, shock chains, or zero-kick recoil.
Permanent Bond: Cannot unscrew freely; breaking a weld scraps the relic and hurts weapon wear until fixed at camp.pcgamer.com+ 1
more_horiz
5. The Complete 60-Level Master Roadmap (Three Seasons, Zero Filler)
To keep 60 levels fresh from start to finish, every season moves through four distinct real-world biomes (12 biomes total) and follows horror's Inverted-U Pacing Rule—always placing short quiet camps, treasure puzzles, or exploration beats between intense action and terror spikes so players never feel numb.tryevidence.com+ 2
Season 1: The Second Crown (Levels 1–20)
Mood: Fast modern-to-ancient treasure hunting (L1–L4 modern Egypt → L5 first pyramid entry → L17–L20 mummies wake up!). Goal: Catch the traitor.
Lvl
Level Title
Setting / Biome
Parkour, Combat & Crafting Beat
Story, Mind Replay & Twist Clue
1
Rain on Pier Nine
Alexandria Harbor Docks
Basic movement, wall-kicks, pistol + rusted knife fight against dock smugglers; first gold stash.
Crate cracks; Jashu grabs the Sky-Iron dagger and gets a 3-second eclipse throne flash ("Nesu-Nakht..."). Old Khaled pours hot tea, calling himself "just the farmer."
2
Hall of Erased Faces
Cairo Museum Archive Vaults
Unlock Stone Recall; tap smashed stone to reveal hidden wall hinges and secret relic case.
Mind Room #1: Rebuild the vault break-in. Mentor Dr. Tariq blames Kareem; notice every King Senet statue has its face chiseled off (Plant).
3
Viaduct Chase
Cairo Rainy Metro Viaducts
High-speed 2.5D rooftop wall-running, gunfire from background trains, first sword parries.
Nour joins to track the Scarab signal; refuses a gold wrist cuff because it feels "tied" (Plant).
4
The Auction Ship
Nile Cargo Freighter Hold
Tight stealth-action; gun-parry training against heavy armored Iron Wing guards.
Steal Heart Scarab Shard #1 from Kareem's ship; find a broken clay curse piece carrying the nickname Nesu-Nakht.
5
Fifty-Four Degrees
Dahshur: Bent Pyramid Base (First Pyramid Entry!)
Unlock Weight Shift; run horizontally across the Bent Pyramid's steep 54° smooth casing.pharaonicsvisiontours.com+ 1
BOSS 1: The Sand Warden (ancient gravity-sand trap guardian at the north entrance). Enter the lower corbelled chamber.
6
Two Doors, One Grave
Bent Pyramid Interior
Dual-passage puzzle linking the pyramid's real north and west entrances; dodge sand-drain gates; unlock first secret gold vault.pharaonicsvisiontours.com+ 1
Mind Room #2: Find an unmarked coffin wrapped in goatskin with a tiny clay doll. Dr. Tariq calls it "standard burial magic" (Plant).en.wikipedia.org+ 1
7
The Angle Breaks
Bent Pyramid Upper Shaft
Use Weight Shift to flip cracked stone from crushing into stretching force, blasting an escape!
Jashu hears a quiet voice inside the stone telling him to "count to forty-seven." Spot dry torn linen snagged behind a sealed door.
8
Red Dust Workbench
Dahshur: Red Pyramid Camp
Unlock Cold Weld crafting! Fuse your first hybrid weapon (Air-Dart Pistol + Sky-Iron Bayonet) and spend gold at camp.
Quiet relief level. Camp talk with Nour and Old Khaled; Khaled refuses to touch bare iron, blaming "stiff fingers" (Plant).
9
Forty-Three Degrees
Red Pyramid Corbel Halls
Vertical wall-run climbs up stepped corbelled ceilings; ambush by Iron Wing snipers in background lanes.pharaonicsvisiontours.com
Grab Scarab Shard #2; find a mural of a hooded scribe leading a chained youth up temple steps—face scraped off.
10
The Unfinished Giant
Aswan: Rose Granite Quarry
Parkour across the giant cracked Unfinished Obelisk; quartz Stone Recall sparks light up dark quarry pits.youtube.com+ 1
BOSS 2: Iron Wing Gunship & Crane Rig (shift crane load paths sideways to smash the chopper).
11
Pink Stone Echo
Aswan Deep Trench
Wet-sand slide chase down quarry ramps; bounce ricochet bullets off angled granite faces.iop.uva.nl
Kareem corners Jashu—then shoots a falling rock block away from Jashu, yelling, "Stop reading Tariq's fairy tales!" (Reminder).
12
Barge on the Nile
Night River Convoy
Moving barge-to-barge parkour lit by swinging lanterns; water-soaked stone blocks Stone Recall (teaching weakness!).ascelibrary.org
Mind Room #3: Rebuild a boat ambush—first Mind Lie glitch where Jashu's brain paints a mercenary jacket over a friend!
13
The Quarry Kiln
Old Smelter Ruins
Cold-weld enemy gun turrets jammed mid-fight; unlock Piezo-Quartz Rail Core for crafting.
Nour reads the back of Scarab Shard #2: Spell 30B ("Do not witness against me") is carved backward.vedajyoti.org
14
Granite Cage
Aswan Underground Shaft
High-tension horror trap: a sand-drain portcullis seals the doors while masked cult hunters stalk by sound.youtube.com
Survive by dropping loud gun mods and using silent air-darts + crisp blade parries; spot fresh claw scratches inside a stone tomb wall.
15
Climb to Mefkat
Sinai: Serabit el-Khadim Cliffs
Dizzying 850 m sandstone cliff parkour; strong desert winds push jumps; rope-grapple + wall-run combos.biblical-archaeology.org
BOSS 3: Captain Rashid (The Misled Mercenary) — fast sword-and-pistol rooftop duel on tall stone slabs.
16
Forest of Stones
Serabit el-Khadim Stelae Field
Stealth sniper hunt woven through the site's real forest of carved stelae; shoot background spotters through gaps.biblical-archaeology.org
Old Khaled pours bitter camp tea; Jashu suffers a brief double-vision flash of a golden banquet cup.
17
The First Alphabet (Mummies Wake!)
Sinai Turquoise Mine Tunnels
Tight mine-cart collapse run; decode real Proto-Sinaitic rock letters ("for Ba'alat"). Taking Shard #3 breaks the tomb ward—first Linen Husk mummies tear out of sealed alcoves!biblical-archaeology.org
Mind Room #4: Uncover a miner's hidden wall note warning of a king who "paid two lives for one eclipse."
18
Cave of the Turquoise Lady
Hathor Cave Shrine & Sealed Crypt
Tight mummy survival-horror lit by orange quartz sparks! Introduces wall-creeping Tomb Crawlers and Scarab Mimics inside gold chests; craft Electrum Strip mod.
Kareem's crew breaks in—only to fight back-to-back with Jashu against waking mummies and clay-masked cultists!
19
Broken Seal
Inner Shrine Vault
Vertical shaft climb escaping rising mine fumes; armored Khopesh Guardians rush both foreground and background depth lanes during a Weight Shift bridge collapse.
Jashu secures Scarab Shard #3 and notices the dead cultists carry Dr. Tariq's private Cairo museum keycards.
20
The Oath Stone
Serabit el-Khadim Summit
Three-phase finale fighting through waking mummies into the breaking sandstone shrine as a red sandstorm hits.
BOSS 4 (S1 FINALE): Kareem, The Framed Guard. Mid-fight, Stone Recall hits the Oath Stone: THE TURN! Kareem protected Nesu-Nakht; Dr. Tariq drugged his cup! Tariq blasts the mummy-filled cave shut, steals the Scarab, and leaves Jashu buried.
more_horiz
Season 2: Forty-Seven Days (Levels 21–40) [DEV-ONLY SPOILER ARC: Substitute King]
Mood: Deep psychological survival horror, flooded tombs, evolved mummies, and mistrust. Goal: Face the truth of the mirror.
Lvl
Level Title
Setting / Biome
Parkour, Combat & Crafting Beat
Story, Mind Replay & Twist Clue
21
Six Meters Under
Sunken Thonis-Heracleion: Harbor Rim
Jashu, Nour, and wounded Kareem dive into air-pocket temples 6–10 m beneath Abu Qir Bay. Introduces Drowned Husks; wet stone blocks Stone Recall!en.wikipedia.org+ 1
Track Dr. Tariq's research boat parked above the sunken port; heavy silence replaces Season 1's swagger.
22
The Broken Mirror
Sunken Temple of Amun
Unlock Self-Blind! Make cult diver-guards and Drowned Husks flinch at their own raised weapons.
First horror blowback: overusing Self-Blind drains Lucidity and makes Jashu hear phantom breathing inside his own helmet.pmc.ncbi.nlm.nih.gov
23
Bronze in the Silt
Heracleion Canal Wreck
Muddy low-sight waters; follow Weight Shift force lines to wall-run along leaning sunken pillars.theguardian.com
Scavenge preserved ancient bronze scales, gold coins, and Greek weapons; craft Silent Hydraulic Bolt mod.en.wikipedia.org+ 1
24
The Backward Scarab
Sanctuary of Neith
Dry air-locked vault beneath the sea floor; Mind Room #5 asks you to break TWO stacked Mind Lies at once.en.wikipedia.org
Prove Heart Scarab Spell 30B was flipped backward to mute Jashu's own memory, not hide crimes (Reminder).vedajyoti.org
25
Drowned Oracle
Great Canal Lock
Room slowly fills with water, forcing constant wall-runs onto hanging bronze chains and high pillars.
BOSS 5: The Silt Choir (blind underwater sound-hunter copying Jashu's heartbeat—beaten using Self-Blind).
26
Road to Kush
Sudan: El-Kurru Royal Road
Relief break into bright Nubian desert sun; fast convoy chase across sandstone ridges.en.wikipedia.org+ 1
Kareem shares his family's hidden Kushite ledger: Dr. Tariq's bloodline has funded eclipse digs for 200 years.
27
The Twin Caskets
Nuri Flooded Staircase
Descend Reisner's famously flooded burial stairs; hold collapsing steps overhead with Weight Shift while Canopic Stalkers pace you in the background lane!en.wikipedia.org
Mind Room #6: Find a second small wooden coffin next to an unmarked royal tomb—matching Nour's height and wrist scars (Reminder).
28
Fifteen Tons of Granite
Nuri Subterranean Chamber
Puzzle tomb built around a 15.5-ton Kushite granite coffin (modeled on King Aspelta's tomb); shift the 4-ton lid's load to open a secret treasure shaft.en.wikipedia.org
Pure architectural dread (House of Leaves style): a stairway Jashu just walked down is now three meters narrower behind him.reddit.com+ 1
29
Ringing Rocks
Meroë Dam Outskirts
Sound-stealth level using real ancient Nubian ringing rocks to bait Khopesh Guardians onto weak ledges.en.wikipedia.org
Spot tea mug rings inside a sealed vault nobody else entered—matching Old Khaled's tin cup (Reminder).
30
The Smashed Tops
Meroë North Cemetery
Bright daylight parkour across 41 steep Nubian pyramids—many missing their pointed tops from Giuseppe Ferlini's 1834 raid.en.wikipedia.org+ 2
BOSS 6: The Hollow Double (Sheut) — shadow assassin wearing Jashu's exact moveset and crafted gun build!
31
Forty-Seven Days
Jebel Barkal: Temple of Mut
Mind Room #7 inside painted white-clay, ocher, and deep-blue coronation murals; match royal tally lines to unlock a hidden gold vault.nationalgeographic.com
Uncover a court scroll recording a "47-day king called Nesu-Nakht" put to death right after a solar eclipse (Reminder).en.wikipedia.org
32
Haboob
Meroë Sandstorm Gauntlet
Blinding red-orange haboob sandstorm drops sight to 3 meters; fight ambushers and Tomb Crawlers by Stone Recall sparks and gun flashes.nationalgeographic.com
Nour disappears briefly in the dust and comes back pale, swearing she heard Old Khaled speaking ancient Egyptian over a hidden radio.
33
Iron of the Sky
Kushite Royal Smeltery
Deep underground ironworks; scavenge raw space-iron to Cold-Weld Tier-2 Sky-Iron Blade and Ricochet Rail gun tip.
Kareem admits the truth: he never wanted the crown—his family swore to kill whoever sits on the eclipse throne so no victim suffers again!
34
The Clay Pit
Sub-Pyramid Curse Vault
Pure survival horror! Rows of life-sized clay curse statues and Linen Husks pack a dark hall—and several stand totally still.cojs.org
Smash the wrong statue and the room wakes up; use Self-Blind to see which statues flinch!
35
The Chained Queen
Meroë South Burial Vault
Sand-drain trap room where Jashu protects Nour in the background lane while fighting Khopesh Guardians in the foreground lane.
BOSS 7: The Clay Judge (Pebek's Echo) — swings dual scale-chains; phases trigger fake HUD warnings (Eternal Darkness style).reddit.com+ 1
36
Steel Inside Stone
Hidden Black-Site Lab (Giza Bedrock)
Shocking visual clash: white glass halls and steel servers bolted straight inside 4,600-year-old pyramid relieving rooms!
Old lab security tapes automatically blur out Old Khaled's face (Reminder).
37
Memory Ward
Black-Site Observation Wing
Stealth-horror run past glass cells; read files proving Tariq's ring studied Betrayal Blindness and Cryptomnesia to trick past Substitutes.dynamic.uoregon.edu+ 1
Mind Room #8: Watch old film of two earlier Substitutes (1919 and 1974) walking willingly into the exact same trap.
38
Load Failure
Underground Power Core
Fast action breakout! Use Weight Shift to rip steel catwalks down onto armored shock guards and Canopic Stalkers.
Dr. Tariq pleads over the speaker for Jashu to run away—not to save Tariq, but to keep the lab's "real owner" from waking.
39
The Farmer's Door
Relic Vault Hall
Tight gauntlet of laser-rigged stone portcullises and mirror-shielded guards; cold-weld enemy rifles shut to save low ammo.
Find the original Death-Omen Pin built to stitch the written eclipse curse onto Nesu-Nakht's robes.en.wikipedia.org
40
The Unaltered Tablet
Core Archive Room
Painful two-phase mentor sword duel against Dr. Tariq, who blocks cleanly instead of going for kill shots.
BOSS 8 (S2 FINALE): Dr. Tariq, The Guilty Scribe. Tariq shatters Jashu's Betrayal Blindness by pressing his hand onto the real tablet: THE PRESTIGE! Jashu (Nesu-Nakht) was the 47-day Substitute King! A silenced bullet kills Tariq instantly. Old Khaled steps out walking tall, takes Nour, and drops down the underworld shaft.
more_horiz
Season 3: The Twelve Hours of Silence (Levels 41–60)
Mood: Relentless action-horror grand finale uniting every skill, weapon, parry, and power across the Amduat's twelve gates. Goal: End the cycle forever.
Lvl
Level Title
Setting (Amduat Hour & Site)
Parkour, Combat & Crafting Beat
Story, Mind Replay & Twist Payoff
41
Horn of the West
Amduat Hour 1: Western Gate
Dive down the hidden shaft under Giza into the vast ancient ruin; wall-run between twin slamming granite gates.en.wikipedia.org+ 1
Kareem holds the top breach and tosses Jashu his last ammo pack: "Don't die wearing his clothes."
42
Waters of Nun
Amduat Hour 2: Dark Canal
Flooded underground waterways; swing on rusted chains over black water filled with Drowned Husks where wet stone blocks Stone Recall.en.wikipedia.org+ 1
Follow Nour's dropped flare shells; hear Khaled's calm voice echoing across the water.
43
Split River
Amduat Hour 3: Waters of Osiris
Four parallel stone barge lanes; leap across depth planes while dodging cult boat gunners and falling roof beams.en.wikipedia.org
Mind Room #9: Piece together Khaled's body-stealing trail—he has hopped into a fresh host every eclipse since the Bronze Age.
44
Shattered Cartouche
Hour 3 Sunken Treasury
Loot the grand royal treasure vault and craft Tier-3 Apex Cold-Weld builds (Dual-Mode Sky-Iron Carbine + Piezo Shock Edge).
Find a wall listing every past Substitute's erased birth name—only the bottom line is still empty: Jashu's.
45
She Who Cuts Souls
Hour 3–4 Boundary Gate
Fast vertical fight arena lined with spinning stone weights and wall-run ledges.sofiatopia.org
BOSS 9: The Gatekeeper Twins (Ka and Ba) — ground brute + airborne background twin; sync Weight Shift + gun parries to fell both together.
46
Land of No Light
Amduat Hour 4: Desert of Sokar
Pitch-black zig-zag sand maze built right from Hour 4, where sight fails and only sound guides the way!en.wikipedia.org+ 1
Terrifying horror level: zero flashlight! Navigate past Tomb Crawlers solely by Stone Recall orange quartz flashes and footsteps.
47
The Serpent Track
Hour 4–5 Narrow Gorge
High-speed wet-sand slide escape as giant stone jaws close behind Jashu; fire backward while sliding.
Hear Nour tapping SOS through a granite air shaft—she is still alive ahead in Hour 6!
48
Cavern of Opposites
Amduat Hour 5: Mound of Sokar
Waterfalls meet burning oil vents; jump rapidly between dry Stone Recall ledges and wet Self-Blind bridges.en.wikipedia.org
Mind Room #10: Free Nour from a holding cell! She regains her full memory as Tiyen, the Substitute Queen, and backs Jashu up on radio.
49
Fire Ring Crossing
Hour 5 Lake of Fire
Pure parkour showcase: Weight Shift ceiling-runs over fire pits while cold-welding broken chains mid-air!en.wikipedia.org
Nour picks up a deep 2.3 Hz vibration shaking their bones—realizing the whole ruin is tuned like a giant stone bell.researchgate.net+ 1
50
Midnight Union
Amduat Hour 6: Deepest Waterhole
Circular underground cathedral where Khaled's past stolen hosts rest inside granite alcoves.glosaurus.com+ 1
BOSS 10: The Many-Headed Vessel (Senet's Past Husks) — mummified puppets of Khaled's past bodies attack in waves; break their hive with Self-Blind!
51
The Knife Gate
Amduat Hour 7: Path of Chaos
Pure blade-parry hallway (Nine Sols rhythm test) lined with swinging razors and elite Khopesh Guardians.glosaurus.com+ 1
Unlock the Ring Lock combined move: fuse Stone Recall + Weight Shift + Cold Weld to lock still Chladni lines on shaking stone.sankalpclass.co.in+ 1
52
Coils of Mehen
Hour 7 Binding Engine
Huge spinning granite drum room; run across the turning inner walls using Weight Shift while breaking four bronze locks.
Kareem fights his way down from above to block Khaled's gunmen from hitting Jashu in the back.
53
Caverns of the Sleeper
Amduat Hour 8: Coffer Halls
Quiet, chilling puzzle-horror level through echoing sealed stone boxes; no cheap jump scares—pure slow dread.factum-arte.com+ 1
Mind Room #11 (Final Mind Lie): Jashu breaks his last childhood memory wall and finally hears his mother call his real ordinary birth name!
54
Twelve Oars
Amduat Hour 9: Blood Serpents
Fast moving rail-platform shootout while fire-spitting stone nozzles sweep foreground and background lanes.antiquities.bibalex.org
Final quiet camp workbench before the endgame; warm, brief check-in with Nour and Kareem.
55
Healed Eye
Amduat Hour 10: Guarded Gallery
Steep stepped Grand Gallery climb; three guard squads (bows, spears, rifles) test every sword-and-gun combo.vixra.org+ 1
BOSS 11: The Devourer Engine (Ammit Exo-Rig) — giant stone-and-steel guardian powered by standing sound waves; ride still Chladni lines to crack it open.
56
Pits of the Rebels
Amduat Hour 11: Fire Pits
Relentless wall-run sprint across roaring fire trenches; zero safe ground for 90 straight seconds!glosaurus.com
Khaled taunts Jashu over the intercom using DARVO: "You want the gold just as much as I do—look how many men you cut down to get here."jjfreyd.com
57
The World Encircler
Hour 11–12 Serpent Spine
Climb a huge coiled granite walkway inspired by the Hour 11 serpent vibrating at 2.3 Hz as the real solar eclipse begins overhead!factum-arte.com
Nour prepares a counter-vibration charge above while Jashu clears the waveguide anchors.
58
The Relieving Chambers
Five-Tier Granite Beam Stack
Vertical 5-floor climb through stacked 60-ton pink Aswan granite beams; shift massive beam loads to crack Khaled's shields!researchgate.net+ 2
Khaled drops his humble act for good and twists open his porter's cane, showing the real King's gold seal ring.
59
Tail to Mouth
Amduat Hour 12: Rebirth Tunnel
One-shot cinematic gameplay rush through the collapsing Serpent Conduit—chaining wall-runs, wet-sand slides, gun parries, and sword deflects nonstop!glosaurus.com+ 1
Total eclipse hits. The stone chamber hums at 2.3 Hz as the ancient altar lifts beneath an open shaft to the sky.
60
The Gardener's Dawn
Hour 12: The Dawn Gate
Ultimate 4-phase final boss exam testing every power, sword parry, gun interrupt, wall-run, and Ring Lock skill!
BOSS 12 (FINALE): Old Khaled — King Senet, The Eternal Farmer. Jashu shakes the chamber off 2.3 Hz, cold-welds the death-omen seal onto Khaled's own ring, and speaks his true birth name aloud—ending the cycle forever (Ending A or True Ending B).
more_horiz
Grounding Season 3's Finale in Real 2026 Pyramid Science
Season 3 turns real, newly published geophysics into a playable puzzle and boss fight—while staying completely honest about what is real science and what is game fiction. On May 21, 2026, Mohamed ElGabry and colleagues published an ambient seismic study in Scientific Reports measuring 37 spots inside and around Khufu's Great Pyramid. Their measurements revealed why the roughly 4,600-year-old monument survives earthquakes: its uniform natural vibration averages ~2.3 Hz (spanning 2.0–2.6 Hz), with the four tested granite pressure-relieving chambers (48.86–61.07 m high, part of the five-tier beam stack above the King's Chamber) holding steady at 2.4 Hz and actively cutting seismic shaking—far separated from the surrounding ground's 0.6 Hz peak.researchgate.net+ 4
Keeping real science separate from fiction makes the game smarter: ElGabry and his team explicitly warn that seismic data alone cannot confirm whether ancient Egyptian builders planned that earthquake protection on purpose, and speculative blogs claiming the pyramid acted as a "quartz free-energy power plant" remain unverified and challenged by geology critiques. In Jashu: The Substitute Crown, the real pyramid is an honest human tomb—while Old Khaled's secret underground cult hijacked its real 2.3 Hz quiet zone so their forbidden sound-lock could run undisturbed! In Levels 58–60, Jashu uses Weight Shift on the relieving beams to pull the chamber down from 2.4 Hz toward the 0.6 Hz ground band, letting the earth's own vibration crack Khaled's shield wide open!sci.news+ 2
6. Twelve Multi-Phase Twist Bosses (Four Per Season)
No boss here is a dull giant health bar. Taking cues from Prince of Persia: The Lost Crown's multi-phase Vahram fight, Nine Sols' parry-master final exam Eigong, Metal Gear Solid's Psycho Mantis, and Batman: Arkham Asylum's Scarecrow, every boss pairs a real phase shift with a story or mind twist.ign.com+ 4
Boss & Level
Name & Type
Story or Psychological Twist
Multi-Phase Arena Shift
Exact Counterplay (Powers, Parkour, Sword & Guns)
1 (L5)
The Sand Warden (Ancient Trap Machine)
Not magic—a real gravity-fed limestone-and-sand tomb trap left running for millennia to crush looters.youtube.com
P1: Heavy sweeping stone arms. P2: Sand drains open, tilting the steep 54° room floor into a lethal slide!
Weight Shift onto walls to stay above the sand slide; shoot background brass plugs; Stone Recall marks cracked chest plates.
2 (L10)
Iron Wing Gunship & Crane Rig (Modern Gunship)
Kareem is not flying it—Dr. Tariq leaked Jashu's location so the ambush would push Jashu to trust Tariq even more.
P1: Chopper strafes from background sky. P2: Drops crane hooks to rip apart the Unfinished Obelisk trench.
360° background aiming (Shadow Complex style) on rotor joints; Weight Shift the heavy quarry crane boom sideways straight into the chopper!reddit.com
3 (L15)
Captain Rashid (Rival Parkour Fighter)
An old student of Dr. Tariq who whispers with his dying breath: "Count how many days until the eclipse."
P1: Fast sword-and-pistol duel on cliffs. P2: Smashes stone slabs into falling mid-air wall-run lanes.
Pure Steel & Spark duel: deflect 4-hit combos to break his balance, gun-parry his red grapple shot, and wall-run across falling pillars.
4 (L20)
Kareem, The Framed Guard (Season 1 Finale)
THE TURN: Hitting the Oath Stone replays history—proving Kareem tried to save Nesu-Nakht while Dr. Tariq drugged the cup!
P1: Brutal heavy-blade + shotgun clash while mummies claw at the shrine doors. P2: Storm rips open the shrine; Kareem fights defensively shouting the truth. P3: Sudden joint escape as Tariq blows the cave!
Deflect heavy swings to charge Stone Recall, then strike the central Oath Stone during Phase 2 to shatter Jashu's false rage!
5 (L25)
The Silt Choir (Blind Underwater Hunter)
Hunts strictly by mimicking Jashu's own heartbeat and breathing inside flooded stone vaults.
P1: Stalks invisibly in muddy background water alongside Drowned Husks. P2: Water rises, forcing constant wall-runs across hanging bronze chains!
Wet rock kills Stone Recall; swap to silent Air-Darts and hit Self-Blind right before it lunges so it attacks its own echo!ascelibrary.org
6 (L30)
The Hollow Double (Sheut) (Shadow Mirror Assassin)
4th-Wall Twist: Reads Jashu's exact current crafted gun build and most-used sword combo (homage to Psycho Mantis reading player data)!reddit.com+ 1
P1: Mirrors your exact gun range and wall-run routes across Meroë's pyramids. P2: Splits into foreground and background shadow copies.
Swap tactics mid-fight! Cold-Weld a fresh barrel tip or change your combo rhythm—if you repeat your favorite move twice, the Double parries you cleanly!
7 (L35)
The Clay Judge (Pebek's Echo) (Horror Manifestation)
Mind-Glitch Twist: As Betrayal Blindness cracks, your HUD lies (Eternal Darkness / Scarecrow homage)—showing fake "0 AMMO" alerts and flipped health bars!whatculture.com+ 1
P1: Swings giant balance-scale chains across both lanes. P2: Fakes a screen-freeze glitch and turns the tomb into a red-lit courtroom!
Ignore fake UI panic! Read physical boss swings; Cold-Weld its scale chains to iron floor rings to pin it open for gun-parry finishers.
8 (L40)
Dr. Tariq, The Guilty Scribe (Season 2 Finale)
THE PRESTIGE: Tariq lets Jashu win so Jashu will touch the Unaltered Tablet and learn he was the 47-day Substitute King—seconds before Old Khaled kills Tariq!
P1: Master fencer parrying wild slashes (Sekiro rhythm). P2: Drops smoke and uses lab glass walls to force close reflection duels.
Crisp sword parries + Self-Blind to slip past his guard; direct bullets get deflected unless you bank Ricochet Tip shots off granite walls!
9 (L45)
The Gatekeeper Twins (Ka and Ba) (Amduat Dual Guardians)
One holds the body (Ka), one holds the spirit (Ba)—if one dies alone, its twin revives it instantly.simple.wikipedia.org+ 1
P1: Ground brute slams shockwaves while winged spirit snipes from background air. P2: Both swap depth lanes every 10 seconds!
Drop both health bars evenly; Weight Shift the flying Ba straight into the floor while gun-parrying Ka's red charge to end both at once.
10 (L50)
The Many-Headed Vessel (Senet's Stolen Bodies)
Each mummified attacker wears clothes from a different era (1919 explorer, 1974 soldier, Bronze Age priest)—all past hosts Khaled stole and discarded!
P1: Hive-mind rush across Midnight Cathedral rings. P2: Bodies link into a huge bone-and-gold serpent coiling around the pit.
Self-Blind scrambles the hive so husks swing at each other; fire Piezo-Quartz stun arcs to clear waves without burning rare ammo.
11 (L55)
The Devourer Engine (Ammit) (Acoustic Stone Titan)
Built to weigh the Substitute's heart and crush rebels; driven by the Grand Gallery's booming standing waves.mythology.stackexchange.com+ 2
P1: Shakes floor plates that throw Jashu airborne off vibrating zones. P2: Changes pitch rapidly, redrawing safe Chladni lines live!
Watch the jumping sand to stand only on dead-still Chladni lines; drop Ring Lock pins with Cold Weld to split its chest armor.sankalpclass.co.in+ 1
12 (L60)
Old Khaled — King Senet, The Eternal Farmer (Grand Finale)
FINAL EXAM & REVERSAL: The gentle camp cook fights with cold mastery of all four powers—using Jashu's own skills against him (Eigong / Vahram caliber).ign.com+ 1
P1 (The Farmer): Calm cane-blade parries and crisp handgun shots. P2 (The Pharaoh): Fires the 2.3 Hz resonance, ripping stone beams into floating wall-run lanes. P3 (The Eclipse): Tries to erase Jashu's Ren—letters literally vanish from the screen! P4 (The Reversal): Jashu drops the room to 0.6 Hz for a bare-steel last clash!
Demands every skill from Levels 1–59: Weight Shift on floating granite beams, Stone Recall to shatter his 2.3 Hz shield, Self-Blind to break his soul-swap grab, Cold Weld to lock the Death-Omen Seal onto his ring, and one last Sky-Iron Deflect as Jashu speaks his true birth name!
more_horiz
7. Godot 4.7 Performance Rules and Plain-English Script Checklist
Because your shipped game JASHU RAJ (THE GAME) CASE 1 is already built in Godot 4.7 as a 2.5D action platformer exporting to Web (JavaScript/WebAssembly), Android APK, and Windows EXE, this 60-level trilogy must target Godot 4.7's Compatibility renderer (OpenGL 3.3 / GLES3 / WebGL2) from Day 1—keeping performance smooth on your Dell Latitude 5490 (8th-gen Intel Core i5-8350U, integrated Intel UHD Graphics 620, 8–16 GB DDR4 RAM) as well as mid-range Android phones and browsers. Building levels around desktop-only Forward+ lighting and trying to shrink them down for browsers or phones later breaks visuals and kills framerates.jashwanth-raj.github.io+ 7
Two quick source notes keep those performance benchmarks honest: the 14.2 ms → 4.1 ms (22 → 58 FPS) MultiMeshInstance3D drop comes from a Godot optimization guide case study (Summer Engine docs), and the 12 FPS → 60 FPS minimum / 120 FPS typical combat jump comes from a solo developer's Reddit breakdown of Apple Man Sam running Godot 4.6's Forward+ renderer rather than Compatibility. Even so, both core techniques—collapsing repeated draw calls into MultiMesh batches and replacing heavy bullet physics nodes with flat array math—directly attack the exact CPU and draw-call bottlenecks that slow down browser, Latitude 5490, and mobile Compatibility builds.docs.summerengine.com+ 1
Five Practical Godot 4.7 Build Rules for 60 Smooth Levels
1.
Turn the 8-Light Limit Into Horror Atmosphere: Godot 4.7's Compatibility renderer caps active lights at 8 omni/spot lights per object and 1 directional light, with no SDFGI, VoxelGI, or volumetric fog. Follow clean Godot 4.7 lighting discipline: place one main key light (an eclipse shaft or skylight), brighten dark corners cheaply with WorldEnvironment ambient fill, bake static tomb bounce light using LightmapGI, switch off shadows on distant lamps (shadow_enabled = false), and keep filler shadow maps at 1024. Although Godot 4.7 added AreaLight3D, area light textures do not run in Compatibility—use crisp OmniLight3D torches plus emissive lightmaps, and let deep black shadows raise horror dread.slicker.me+ 6
2.
Batch Repeated Ruins and Combat Shots: Never drop 200 separate MeshInstance3D stone slabs, clay statues, or stelae into one room—group repeated props into MultiMeshInstance3D. For fast gunfights with ricochet bullets and flying sparks, keep projectile math in PackedFloat32Array pools checked against a simple spatial hash grid instead of spawning heavy per-bullet physics nodes.docs.summerengine.com+ 1
3.
Stream 60 Levels in Small Packs (Not One Giant Web File): Stuffing 60 levels into one big HTML5 .pck file makes browser loading crawl. Split the game into a slim Core Engine pack plus separate per-chapter resource packs loaded cleanly via ResourceLoader.load_threaded_request(), and pre-warm custom shaders (cyan Mind-Room tint and orange Stone Recall rings) off-screen during title cards to prevent mid-fight stutters.reddit.com+ 1
4.
Lock 2.5D Movement Cleanly on Two Z-Lanes: Keep Jashu's CharacterBody3D snapped cleanly to two exact Z-depth tracks (Z = 0.0 front and Z = -4.0 back) with raycast-checked lane hops and simple box/capsule collision shapes instead of heavy concave meshes. Run slow AI checks and light distance toggles on 10 Hz timers rather than every 60 Hz frame, and compare distances with distance_squared_to().docs.summerengine.com+ 1
5.
Use Godot 4.7's New Control Offset Transforms for Mind & Glitch UI: Godot 4.7's offset_transform_* properties on Control nodes let Cold-Weld crafting grids, Mind-Room clues, and Boss 7's fake sanity-glitch alerts shake, slide, and scale inside containers without breaking menu layouts or mouse hover targets.godotengine.org
Plain-English Dialogue & Clue Checklist (Keeping Every Word Sharp)
Run every dialogue line, memo, and boss taunt across all 60 levels through this 4-step filter grounded in Orwell and Hemingway:orwellfoundation.com+ 1
Pick short everyday words first. Write "he hid the seal" instead of "he concealed the royal insignia."
Show fear and guilt through hands and props, not speeches. Instead of "I feel betrayed," show Jashu's knuckles turning white around Dr. Tariq's torn Cairo museum keycard.
Keep clue memos tight (30–60 words max). Follow Silent Hill 2's clean note habit—every paper note should hold one real human feeling and one concrete puzzle or twist clue.pushsquare.com
Write double-meaning lines that hit twice. Compare a flat base-level line against our locked simple-English version:
Base-Level Line: "Jashu, you are the ancient king reborn, and we must stop the evil traitor before the eclipse!" (Explains everything upfront, kills mystery.)
Locked Simple-English Line (Old Khaled, Level 1): "Drink it while it is hot, boy. Crowns are heavy. A smart man stays in the kitchen and lets someone else wear the gold." (25 plain words—sounds like warm camp humor at Level 1, and hits like ice water at Level 40.)
8. Complete Game Flow: Title Screen, Opening Intro, and All UI Screens
Antigravity must build the complete screen flow so the game launches cleanly on Android, Web, and Windows—never dropping players straight into an unfinished test room.
1. Boot & Title Screen (res://ui/title_screen.tscn)
Background: Slow-panning 2.5D scene of a rain-washed Egyptian stone doorway half-buried in sand, lit by a single flickering torch (OmniLight3D) and faint blue-gold floating dust motes.
Center-Left Title Stack: Gold carved game logo JASHU: TOMB OF THE ECLIPSE (with optional tagline "Forty-seven days to break the curse.") above five clean vertical buttons (Continue [hidden if no save], New Game, Level Select, Settings, Exit [hidden on Web]).
First-Launch Orientation Rule (Mobile/Web): Force Landscape orientation (sensor_landscape) on Android; on Web mobile browsers, show the clean SWITCH TO LANDSCAPE FULLSCREEN prompt already familiar from Jashu Raj Case 1.jashuraj.github.io
2. Opening Intro Sequence (res://ui/intro_sequence.tscn — 75 Seconds Total, Skippable)
To stay ultra-lightweight on your Latitude 5490 and mobile downloads, do not render heavy 3D movies. Use 4 illustrated 2D key-art slides (1920x1080 PNGs you generate) with slow Ken Burns zoom/pan, atmospheric sound effects, looping Egyptian oud/rain music, and short 1-sentence subtitles:
Slide
Duration
Visual You Generate
Audio & Subtitle (Plain English)
1
0:00–0:18
Dark eclipsed sun over an ancient stone palace; priests place a gold crown onto a kneeling young man's head.
Deep low wind + distant bronze gong. "Three thousand years ago, the sun went black over Egypt."
2
0:18–0:36
Close-up of a dark iron dagger flashing behind the crowned king's neck while shadows watch from stone pillars.
Sharp steel ring + soft heartbeat. "They called him Nesu-Nakht—Victorious King. Forty-seven days later, his own court cut his throat."
3
0:36–0:55
Match-cut from the ancient dagger to a rain-soaked modern wooden crate stamped CAIRO on a dark harbor dock.
Heavy rain + harbor foghorn. "Some debts do not stay buried in the sand."
4
0:55–1:15
Jashu adjusting his leather strap and pistol under a glowing dock lamp as thunder rolls across Alexandria Harbor.
Rain intensifies → cross-fades straight into Level 1 gameplay. "Alexandria Harbor. Midnight. Forty-seven days to the next eclipse."
more_horiz
3. Required Non-Gameplay Screens (Every Screen Must Exist)
Screen Scene
Trigger
Required Elements & Behavior
Pause Menu (pause_menu.tscn)
Tap top-right Pause button or press Esc
Freezes tree (get_tree().paused = true), blurs background gently. Buttons: Resume, Restart Checkpoint, Controls / Settings, Quit to Title.
Death / Retry Screen (death_screen.tscn)
Player HP reaches 0 or fatal pit fall
1.2-second slow-motion collapse + desaturated dark gold fade. Displays simple hint tied to killer (e.g., "Tip: Fire your pistol when a foe flashes red"). Buttons: Retry Checkpoint (instant reload), Load Camp.
Level Complete Screen (level_complete.tscn)
Reach Level Exit Trigger
Shows Level Title, Time, Gold Collected, Scarab Shards (X/4), Mind Lies Broken (X/Y), and Stealth/Combat Rank (S/A/B/C). Auto-saves before loading next level or Camp.
Camp & Cold-Weld Forge (craft_screen.tscn)
Interact at Camp Workbench or tap CRAFT near bench
Split panel: Left = 4-Slot Gun Blueprint (Frame, Core, Barrel/Tip, Ancient Relic Weld) + live stats bar (Damage, Noise, Weight, Reload); Right = Scavenged Parts & Shop (spend Gold for ammo, med-kits, repairs). Shows loud warning before applying a permanent Cold-Weld.
Mind-Room Overlay (mind_room_hud.tscn)
Enter a crime-scene reconstruction zone
Bottom timeline scrubber (<< Rewind, Play/Pause, Fast-Forward >>) + top clue counter (Clues Matched: 2/3) + glowing BREAK LIE button when Jashu's cursor hovers over a mismatch between the ghost replay and orange Stone Recall marks.
Settings Screen (settings_menu.tscn)
Title or Pause -> Settings
Master/Music/SFX volume sliders, Graphics Preset (Low for 60 FPS on old phones / Medium default), Touch Controls Opacity & Scale slider (Android), Subtitle Size toggle.
more_horiz
9. 2.5D Visual Style Bible, Camera Architecture, and Full Android/PC HUD Blueprint
This section defines exactly how the game looks on screen—matching the gritty, torchlit, high-contrast 2.5D Egyptian tomb look of your Android concept layout while keeping performance locked at 60 FPS on integrated GPUs and phones.
1. Locked 2.5D Art Direction & Godot Sprite3D Rendering Rules
Hybrid 2.5D Look ("Painted 2D Heroes in Torchlit 3D Ruins"): Every character, enemy, mummy, and Mind-Room ghost is a crisp 2D animated sprite (AnimatedSprite3D or Sprite3D) moving inside low-poly 3D environments (carved sandstone blocks, cracked pillars, ruined bridges, wet harbor cranes, and deep background vaults).
Color Palette: Warm flickering amber torchlight (#FF9E3D) against weathered sandstone (#6E563F) and deep obsidian shadow (#0D0F14), contrasted sharply by cyan-blue Mind-Room ghosts (#3AE8FF), orange Stone Recall quartz cracks (#FF6B1A), and crimson Red-Unblockable attack flashes (#FF2A2A).
Mandatory Sprite3D Settings (Godot 4.7 Compatibility):
Set alpha_cut = SpriteBase3D.ALPHA_CUT_DISCARD (alpha scissor) on ALL character and enemy sprites. Never leave the default ALPHA_CUT_DISABLED (alpha blend) on gameplay characters, because alpha blending disables shadow casting and causes overlapping mummies to sort in the wrong depth order.spritecook.ai+ 2
Set cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_ON so Jashu and mummies cast crisp real shadows onto stone floors.spritecook.ai
Set pixel_size = 0.008 so a 256 px tall character sprite stands ~2.05 m tall in 3D world units.
Set shaded = true on characters inside well-lit spaces—or pair shaded = false with a lightweight proximity rim-color modulate in dark horror rooms so Jashu's silhouette always stays clearly readable against dark tomb backgrounds.spritecook.ai+ 1
Set texture_filter = BaseMaterial3D.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS for painted/illustrated sprites (switch to NEAREST only if using chunky pixel art).
2. 2.5D Camera & Depth-Lane Architecture
Camera Rig (Camera3D): Perspective projection, FOV = 42°, positioned at Z = +11.5 m, Y = player.y + 2.2 m, angled gently downward (rotation_degrees.x = -7°) so players see both the stone floor path and the grand vertical tomb walls above.
Smooth Look-Ahead & Wall-Run Framing: Smoothly damp camera X with 2.2 m look-ahead in Jashu's facing direction (lerp weight 6.0 * delta), pulling back slightly (Z = +13.0 m) during high-speed wall-runs and boss fights.
Four Strict Z-Depth Layers:
Layer 0 — Foreground Framing (Z = +3.0 m to +4.5 m): Dark archway edges and broken stone pillars passing in front of the camera for dramatic depth (fade out via distance script when overlapping Jashu).
Layer 1 — Primary Playable Lane (Z = 0.0 m): Main stone bridges, wall-run surfaces, foreground enemies, chests, and traps.
Layer 2 — Secondary Playable / Stalker Lane (Z = -4.0 m): Parallel balconies, sniper perches, Canopic Stalker prowl tracks, and Mind-Room ghost projections. Players can aim/shoot into Layer 2 freely and hop between Layer 1 and Layer 2 at marked archways/bridges.
Layer 3 — Atmospheric Vista (Z = -8.0 m to -22.0 m): Giant Anubis statues, deep chasms, distant harbor cranes, or pyramid ceilings using lightweight depth/height fog (never volumetric fog).bugnet.io
3. Complete Android Landscape HUD & Touch-Control Blueprint
Every HUD element below matches your Android concept layout plus the missing Sword/Parry and Power Wheel inputs needed for the full combat loop:
+----------------------------------------------------------------------------------+
| [PORTRAIT] [====== HEALTH ==]   [= SEASON 1 | LEVEL 5: BENT PYRAMID =] |
| [BRAIN]   [ LUCIDITY ====]       OBJECTIVE: REACH THE NORTH CHAMBER    [⚙] |
| (●) 2,450   (🪲) SHARDS: 1/4                                            [||] [MAP]|
| 12/36|
| [CRAFTED PISTOL]|
| |
| 2.5D GAMEPLAY VIEW |
| (Wall-Running, Mind Ghosts, Mummies, Treasure Chests) |
| |
| [SWORD]  [JUMP] |
| (   VIRTUAL   )                                            [DODGE] [SHOOT] |
| (  JOYSTICK   ) |
| [CRAFT] (MIND/POWER)|
| [ WALL-RUNNING • TAP JUMP TO LEAP ] |
+----------------------------------------------------------------------------------+
Screen Region
Widget & Exact Layout Rule
Visual Style & Gameplay Behavior
Top-Left
Jashu Portrait (68x68 dp) + Health Bar (180x16 dp, red) + Lucidity Bar (160x14 dp, cyan-purple with brain icon) + Gold & Scarab Shards (X/4).
Portrait reacts to low HP/Lucidity (bruised/tense expression). Bars animate smoothly on signal updates only—never polled every frame.skillsdirectory.com
Top-Center
Carved dark-stone banner with gold trim (SEASON X | LEVEL Y: TITLE) + 1-line white OBJECTIVE: sub-bar.
Full banner slides in cleanly on level start and fades to compact 35% opacity after 5 seconds so it never blocks vertical tomb jumps.
Top-Right
Settings (⚙) & Pause (`
Bottom-Left (Touch)
Semi-transparent floating Virtual Joystick (132x132 dp ring) implemented with Godot 4.7's VirtualJoystick control.docs.godotengine.org
Controls Left/Right run, wall-run direction, crouch/slide (down), and lane-hop prompts. Auto-hides on PC/Web when keyboard/mouse input is used.
Bottom-Right (Touch)
Ergonomic thumb arc—all buttons 56x56 dp minimum (above Material Design's 48x48 dp minimum) with 12 dp spacing: Jump, Shoot (tap = quick shot / drag = 360° aim), Sword/Parry, Dodge, Craft (highlights near workbenches/welds), and the large 76x76 dp glowing cyan Mind/Power Button.m2.material.io
Mind/Power Button: Short tap triggers active power (Stone Recall / Weight Shift / Self-Blind / Cold Weld / Mind Room); Press & Hold (0.3 s) fans a 4-slice radial wheel to swap active power cleanly with one thumb!
Bottom-Center
Context action pill (WALL-RUNNING • TAP [JUMP] TO LEAP).
Appears only during active prompts, wall-runs, or interactables; automatically swaps button labels between Touch, Keyboard, and Gamepad.
more_horiz
4. Android Safe Area, Multi-Resolution Scaling, and PC/Gamepad Controls
Project Stretch Settings: Set Base Reference Resolution to 1280x720, Display > Window > Stretch > Mode = canvas_items, and Aspect = expand so the UI scales sharply across 16:9 desktops and wide 19:9 / 20:9 Android displays without black bars.skillsdirectory.com+ 3
Notch & Camera-Cutout Protection (Mandatory): Wrap ALL interactive HUD panels inside a root MarginContainer (SafeAreaHUD) that queries DisplayServer.get_display_safe_area() and converts physical screen-pixel insets into scaled viewport coordinates on _ready() and size_changed. Keep full-screen dark horror vignettes and red damage flashes outside SafeAreaHUD so screen edges never show unshaded strips.skillsdirectory.com+ 4
PC Keyboard + Mouse & Gamepad Mapping:
Action
Android Touch
Keyboard + Mouse
Gamepad (Xbox / PS)
Move / Aim
Left Virtual Joystick + Drag Shoot
A / D Move, Mouse Cursor 360° Aim
Left Stick Move, Right Stick 360° Aim
Jump / Wall-Kick
JUMP button
Space or W
A / Cross
Sword Slash / Parry
SWORD button (tap on hit = Deflect)
Left Click (Slash) / Right Click (Parry)
X / Square (Slash), LB / L1 (Parry)
Shoot / Gun Parry
SHOOT button
F or Shift + Click (or dedicated Right/Left swap)
RT / R2
Dodge / Lane Hop
DODGE button
Left Shift / S + Space (Lane Hop)
B / Circle
Active Power / Mind Room
Large Cyan MIND / POWER button
E (Activate) / Q or 1–4 (Switch Power)
RB / R1 (Activate) / D-Pad (Switch)
Craft / Interact
CRAFT button
C (Craft) / Tab (Map & Clues)
Y / Triangle
more_horiz
10. Treasure-Hunting Economy, Lucidity System, and Regular Enemy & Mummy Roster
1. The Treasure-Hunting Gameplay Loop (Gold, Secret Vaults & Greed Risk)
Every level rewards careful ruin exploration—not just running straight to the exit:
Finding Treasure: Gold coins, ancient amulets, and weapon parts sit inside breakable clay jars, wooden chests, hidden alcoves behind cracked false walls (revealed as bright orange veins when tapping Stone Recall), and optional Riddle Doors solved by matching carved wall hieroglyphs.
What Gold Buys (Camp & Workbench): Spend collected Gold + Salvaged Scrap at camp workbenches to buy Ammo Packs (150 Gold), Med-Kits (200 Gold), Weapon Frames & Barrels (400–1,200 Gold), Cold-Weld Repair Kits (300 Gold), and Ancient Treasure Maps (250 Gold, marking secret vaults on the next biome's mini-map).
Greed vs. Survival Risk Rule: Carrying more than 2,000 unbanked Gold inside a tomb makes Jashu's pack audibly clink—widening enemy hearing range by +20% and triggering Scarab Mimic Swarms inside 1 in 4 unchecked gold chests. Tapping a chest once with Stone Recall exposes mimics safely before opening; spending or banking gold at camp resets pack noise cleanly.
2. The Lucidity System (Exact Mechanics & Psychological Escalation)
Range: 0 to 100 (starts every level at 100, or 70 on checkpoint respawn).
What Drains Lucidity: Pitch-black unlit rooms (-2 / sec), Scarab Mimic ambush (-15), casting Self-Blind (-18 per use—creates real cost!), witnessing Mind-Lie horror glitches (-10), taking damage from Cursed Mummies (-6).
What Restores Lucidity: Drinking camp tea (Full 100), lighting a tomb wall brazier (+15), landing a clean Blade-Parry Finisher (+5), shattering a Mind Lie in the Mind Room (+25).
Four Psychological Tiers:
70–100 (Clear): Crisp visuals, accurate HUD, calm footsteps.
35–69 (Uneasy): Soft low heartbeat pulse, whispered ancient syllables ("Nesu-Nakht..."), background tomb statues subtly turn their heads toward Jashu when off-screen.
1–34 (Fractured): Dark purple-cyan screen vignette, phantom footsteps echoing behind Jashu, HUD ammo briefly flickers false red warnings, and ghostly silhouettes drift across normal hallways.
0 (Mind Break): Never causes a cheap instant game-over! Instead, weapon aim sway widens by 25% and a translucent Shadow Stalker spawns in the background lane until Jashu lights a brazier or parries an enemy to push Lucidity back above 20.
3. Complete Regular Enemy & Mummy Roster (Levels 1–60)
All regular enemies follow predictable, learnable tells so players win through skill and powers—never unfair button-mashing:
Enemy ID & Name
First Seen
HP / Posture
Speed & Damage
2.5D Lane Behavior & Attacks
Best Counter & Loot Drop
smuggler_melee Dock Smuggler
S1, L1
45 HP / 40
4.2 m/s, 12 dmg
Patrols Layer 1 with crowbar/knife; 2-hit combo with clear overhead windup.
2 blade deflects break posture → finisher. Drops: 25–50 Gold, 4 Pistol Rounds.
ironwing_rifle Iron Wing Rifleman
S1, L3
40 HP / 30
3.5 m/s, 16 dmg
Holds cover in Layer 2 (background); laser sight turns solid red 0.6 s before firing.
360° background snap-aim or dodge-roll through shot. Drops: 40 Gold, 6 Ammo, Scrap.
cult_shield Shield Cultist
S1, L6
85 HP / 90
3.2 m/s, 20 dmg
Blocks frontal bullets and slashes; charges with Red Unblockable shield bash.
Gun Parry red bash, Weight Shift ceiling rock, or Cold-Weld shield to floor. Drops: 65 Gold, Relic Scrap.
mummy_husk Linen Husk (Basic Mummy)
S1, L17
75 HP / 60
2.8 m/s, 18 dmg + -6 Lucidity
Emerges from sealed alcoves in Layer 1; shrugs off body bullets (50% torso resist); lunges with grab.
Headshots, blade parries, or Stone Recall to stagger dry joints. Drops: 50 Gold, Ancient Linen / Scrap.
mummy_crawler Tomb Crawler (Wall/Floor Mummy)
S1, L18
55 HP / 35
6.2 m/s, 14 dmg + -6 Lucidity
Crawls rapidly along floors, walls, and ceiling beams across Layer 1 & 2; leaps fast at Jashu's feet.
Wall-run above lunge lane + downward pistol fire or Weight Shift slam. Drops: 45 Gold, Quartz Dust.
scarab_mimic Scarab Mimic Swarm
S1, L18
30 HP / —
5.8 m/s, 10 dmg + -15 Lucidity
Disguised as glowing gold piles or open chests; bursts into stinging golden cloud if opened blindly.
Tap floor/chest with Stone Recall first (exposes swarm), then clear with Scatter Choke or Piezo shock. Drops: 80 Gold (real treasure underneath!).
mummy_khopesh Khopesh Guardian (Royal Mummy)
S1, L19
120 HP / 110
4.5 m/s, 26 dmg + -8 Lucidity
Armored royal tomb warrior with curved bronze khopesh; chains 3-hit deflectable strikes into Red Unblockable cleave.
Deflect 3 hits to build posture, then Gun Parry the red cleave! Drops: 110 Gold, Bronze / Sky-Iron Shards.
mummy_drowned Drowned Husk (S2 Sea Variant)
S2, L21
90 HP / 75
3.0 m/s, 20 dmg + -8 Lucidity
Water-logged mummy in sunken Heracleion & Nuri; wet skin dampens Stone Recall sparks.
Silent Air-Darts + Self-Blind (causes it to swing wildly at empty water). Drops: 75 Gold, Preserved Bronze.
canopic_stalker Canopic Stalker (Jackal Tomb Beast)
S2, L27
135 HP / 100
7.2 m/s, 28 dmg + -12 Lucidity
Paces silently in Layer 2 (background) with glowing eyes before lunging suddenly across into Layer 1!
Track background eyes, fire Self-Blind Clock-Freeze Snap mid-lunge, or Gun Parry its leap. Drops: 150 Gold, Rare Relic Part.
more_horiz
11. Exact Physics, Combat, Power Tuning Numbers, and Save/Fail Rules
Antigravity must place all values below into a single exported PlayerConfig / CombatConfig Godot Resource file (res://resources/tuning_config.tres) so you can tweak feel later in the Inspector without touching code. Every timing value uses seconds (delta), never raw frame counts, so 120 Hz phones never halve forgiveness windows.gamedevsuperpowers.com
1. Movement & Platformer Forgiveness Sheet (Grounded in Celeste Benchmarks)
Parameter
Exact Starting Value
Design Reason & Reference
Walk / Sprint Speed
4.5 m/s / 7.0 m/s
Snappy ground speed that fits a 16 m wide camera view cleanly.
Wall-Run Speed & Duration
8.0 m/s; 1.8 s base (4.5 s with Weight Shift)
Feels fast and heroic; Gravity scales to 0.15x during active wall-run.
Jump Height & Variable Hop
3.2 m max; release_gravity = 3.0x; apex_gravity = 0.5x (within ±1.5 m/s vertical speed)
Short tap = quick hop; held jump = crisp hang-time at apex (Celeste feel).gamedevsuperpowers.com+ 1
Coyote Time
0.10 s (6 frames at 60 FPS)
Lets jumps fire cleanly right after running off a ledge; zeroed immediately on takeoff.mekaigames.com+ 2
Jump Buffer
0.10 s (6 frames at 60 FPS)
Remembers early jump presses before landing; zeroed immediately on jump.mekaigames.com+ 2
Ledge / Ceiling Corner Nudge
0.15 m automatic nudge
Prevents frustrating 1-pixel head or toe snags during tomb chases.spritecook.ai
Dodge Roll
0.35 s duration (0.22 s i-frames), 0.40 s cooldown, 9.0 m/s burst
Tight escape tool without letting players spam-roll past every boss.
Z-Lane Hop (L1 ↔ L2)
0.28 s smooth arc (Z = 0.0 ↔ Z = -4.0)
Only allowed at marked archways, bridges, or jump-nodes to prevent clipping.
more_horiz
2. Combat, Parry & Game-Feel Sheet (Grounded in Sekiro & Godot 4 Feel Benchmarks)
Parameter
Exact Starting Value
Design Reason & Reference
Player Max HP / Max Lucidity
100 HP / 100 Lucidity
Clean 100-point scale easy for players to read at a glance.
Sky-Iron Blade Combo
3-hit chain: 18 / 20 / 28 dmg; Posture damage 15 / 18 / 30
Rewards finishing combos when openings appear.
Sword Deflect (Parry) Window
0.20 s (12 frames at 60 FPS), active on Frame 1 (zero startup)
Matches Sekiro's responsive instant-start deflect window; refills +12 Stone Recall energy and +5 Lucidity on finisher.reddit.com+ 2
Gun Parry (Red Interrupt)
0.25 s window during red flash telegraph; 1.8 s enemy stun
Rewards fast off-hand pistol reactions against unblockable attacks.reddit.com
Starter Crafted Pistol
22 dmg body / 44 dmg headshot, 12-round mag (36 max reserve), 0.28 s fire rate, 1.1 s reload
Matches your HUD (12/36 [CRAFTED PISTOL]) while keeping bullets scarce enough for horror tension.
Hit-Stop (Impact Freeze)
0.05 s (50 ms) on heavy slash/parry; 0.08 s (80 ms) on finisher
Sits right inside the proven 40–80 ms sweet spot for crunchy hits.sharik.fr
Hit Flash & Screen Shake
0.08 s (80 ms) white flash shader; 0.25 s (250 ms) trauma-based camera shake
Never uses random jitter; trauma decays quadratically for smooth punch.sharik.fr
more_horiz
3. Four Powers Cost & Cooldown Sheet
Power
Activation Cost / Limit
Cooldown
Range / Duration
Stone Recall
Free tap (emits 12 m noise ring that alerts nearby foes)
2.5 s
14 m orange quartz pulse lasting 4.0 s (fails on wet/submerged rock).ascelibrary.org
Weight Shift
Uses Weight Stamina bar (100 max, drains 22 / sec while held; refills 30 / sec grounded)
0.5 s
10 m beam/slab targeting range; instant wall-run tether.
Self-Blind
Drains -18 Lucidity per cast (keeps players from spamming!)
6.0 s
9 m cone; jams enemy motor/aim filter for 2.5 s.
Cold Weld
Consumes 1 Scrap (combat jam) or 1 Relic Alloy (permanent gun mod)
4.0 s
Touch range (2.0 m); jams enemy weapon permanently or pins boss weapon for 3.0 s.
Ring Lock (S3)
Requires active Stone Recall pulse + 40 Weight Stamina + 1 Sky-Iron Pin
10.0 s
Locks a 4 m safe Chladni zone for 6.0 s.
more_horiz
4. Checkpoints, Fail States & Save File Schema
Checkpoints: Lit campfires, harbor lamps, and tomb braziers trigger an automatic soft chime + golden icon pulse (SAVING...).
Fail States: Reaching 0 HP or falling into bottomless pits reloads the last checkpoint with 100 HP, 70 Lucidity, and kept Scarab Shards/Mind Lies. Unbanked Gold gathered after the last checkpoint drops in a glowing pouch at your death spot (recoverable once).
Save Format (user://save_slot_1.json): Plain human-readable JSON storing current_season, current_level, checkpoint_id, gold_banked, gold_carried, scrap_count, scarab_shards, unlocked_powers, equipped_gun_build (4 slot IDs), mind_lies_broken (array of IDs), and settings.
12. Complete Level 1 Zone-by-Zone Script: "Rain on Pier Nine" (Milestone 1 Vertical Slice)
Antigravity must build Level 1 completely end-to-end first before creating Level 2. Total target runtime: 6–8 minutes. Setting: Alexandria Harbor Docks, Midnight (Heavy Rain, Wet Concrete, Shipping Containers, Warm Sodium Floodlights, Egyptian Smuggler Barge).
Zone 1: Old Khaled's Tea Stall & Dock Gate (X = 0 m to 35 m) — Safe Intro & Movement Tutorial
Start State: Rain falls diagonally across a slick concrete pier. Dr. Tariq stands beside a dark utility van (X = 6 m); Old Khaled sits under a canvas tarp boiling spiced tea on a small stove (X = 11 m).
HUD: Objective banner slides in: SEASON 1 | LEVEL 1: RAIN ON PIER NINE / OBJECTIVE: REACH PIER NINE BARGE.
Opening Dialogue (Short Plain-English Bubbles — Skippable):
Old Khaled: "Drink it while it is hot, boy. Crowns are heavy. A smart man stays in the kitchen and lets someone else wear the gold."
Dr. Tariq: "Ignore him, Jashu. Kareem's crew unloaded a sealed box from Dahshur ten minutes ago. Get inside the barge, grab the relic, and don't let them see you."
Jashu: "Easy job. Keep the engine warm."
Playable Beat: Move right (X = 15 m), climb a stack of wet shipping crates (Tutorial Toast: TAP [JUMP] TO CLIMB • HOLD FOR HIGHER JUMP), leap a broken pier gap (X = 26 m, teaching Coyote Time safely over shallow crates), and smash a locked padlock with the starter Rusted Knife (X = 33 m).
Zone 2: Warehouse Roof & First Wall-Run (X = 35 m to 85 m) — Parkour & First Treasure
Playable Beat: Rain-slick brick warehouse wall stretches across a 7 m alley drop (X = 48 m). Tutorial Toast: SPRINT INTO WALL TO WALL-RUN • TAP [JUMP] TO LEAP.
Hidden Treasure Check (Teaching Exploration Early): Above the second skylight (X = 64 m), a short optional wall-kick reaches a small roof locker holding +150 Gold and a Dock Manifest Note (38 words: "Crate #09 — King Senet Dig, Dahshur. Keep sealed. Do not touch the iron inside bare-handed. Two dockhands quit after hearing knocking from inside.").
Checkpoint #1: Glowing amber floodlight panel at X = 82 m (CHECKPOINT REACHED).
Zone 3: Crane Yard Ambush (X = 85 m to 135 m) — Steel & Spark Combat Tutorial
Encounter: Two smuggler_melee dockhands patrol Layer 1 (X = 96 m, 108 m) while one spotlight sweeps from a background crane (Layer 2).
Tutorial Prompts:
1.
First Smuggler winds up → slow-mo 1.0 s tip: TAP [SWORD] RIGHT BEFORE IMPACT TO DEFLECT. Breaking his posture triggers a crisp finisher (+40 Gold).
2.
Second Smuggler flashes Red Unblockable heavy crowbar swing → tip: RED FLASH! TAP [SHOOT] TO GUN-PARRY.
3.
On a raised catwalk (X = 122 m), one ironwing_rifle sniper aims from Layer 2 (background) with a thin red laser → tip: DRAG [SHOOT] OR AIM TO HIT BACKGROUND FOES.
Loot: Wooden supply chest (X = 130 m) holds +100 Gold, +12 Pistol Ammo, and 1 Med-Kit.
Zone 4: The Smuggler Barge & The Sky-Iron Flashback (X = 135 m to 170 m) — Story Hook
Playable Beat: Drop onto the rocking deck of the Egyptian barge (X = 142 m). Clear one final smuggler_melee guard and approach the glowing cracked wooden crate stamped with a broken Egyptian cartouche (X = 160 m).
The Inciting Moment (Interactive Cutscene — 12 Seconds):
Jashu pries the lid open and pulls out the dark, star-speckled Sky-Iron Dagger (replaces Rusted Knife permanently!).
FLASHBACK HIT: Screen flashes gold-to-black; sound drops to a booming 2.3 Hz heartbeat; cyan-gold Mind-Room ghosts erupt directly around the barge deck (Layer 2) showing a golden throne, an eclipsed black sun, and a shadow slashing toward a kneeling king's throat as a chorus whispers: "Nesu-Nakht... forty-seven days..."
Jashu staggers back clutching his head (Lucidity drops momentarily from 100 to 78, teaching the Lucidity HUD bar!).
Quick Instinct Preview: Two glowing clue points appear on the broken crate (1: chipped royal seal, 2: strange Egyptian clay shard). Inspecting both updates Objective: ESCAPE PIER NINE!.
Zone 5: Harbor Alarm Escape (X = 170 m to 230 m) — Action Climax & Exit
Playable Beat: Harbor sirens wail! Red alarm lights strobe across the rain. A heavy crane hook smashes the barge behind Jashu, triggering a tense 45-second forward escape run:
Chain two rapid Wall-Runs across flooded dock walls (X = 178 m, 196 m), Dodge-Roll under two background rifle shots (Layer 2), leap across a swinging cargo beam (X = 212 m), and defeat one final blocking smuggler with a clean Gun Parry.
Reach Dr. Tariq's open van doors (X = 228 m).
Closing Exchange:
Dr. Tariq (staring wide-eyed at the dagger): "God in heaven... Jashu, that iron isn't from this earth. And you just heard a name nobody has spoken in three thousand years. Get in—we're going to the Cairo Museum."
Trigger: Level 1 Complete Screen → Auto-saves (Total possible Gold: 350+, Sky-Iron Dagger Unlocked) → Ready for Level 2!
13. Creator's Asset Manifest: Your Sprite Sheets, UI Icons, and Music/SFX Shopping List
Because you will generate the sprites and music while Antigravity writes 100% of the Godot code, following these exact dimensions, filenames, and formats guarantees your art and audio drop straight into the project with zero broken imports or cropping bugs.
1. Golden Export Rules for All Sprites & Audio
Character & Enemy Sprites: Always export as transparent .png sprite sheets on an even horizontal grid (256x256 px per frame for humans/mummies; 512x512 px per frame for large bosses).
Facing Rule: Draw 100% of characters facing RIGHT so Godot cleanly flips flip_h = true for left. Keep character silhouettes sharp with clean alpha edges (no fuzzy glowing outer fog baked into character edges, since ALPHA_CUT_DISCARD clips semi-transparent pixels cleanly).spritecook.ai+ 1
Audio Formats (Godot Best Practice): Export Music & Long Ambiance as Ogg Vorbis (.ogg) with clean seamless loops; export Short Combat & UI SFX as 16-bit WAV (.wav) for zero-latency playback.docs.godotengine.org+ 1
2. Milestone 1 (Level 1 + Intro + Core HUD) — Generate These First!
Exact File Path (res://assets/...)
Type & Size
Exact Frames / Content Needed
sprites/player/jashu_sheet.png
PNG Grid (256x256 / frame, 8 cols × 6 rows)
Row 1: idle (4f), walk (4f). Row 2: run (6f), jump_rise (2f). Row 3: wall_run (6f), jump_fall (2f). Row 4: dodge (4f), shoot_aim (4f). Row 5: slash_combo (6f), parry (2f). Row 6: hurt (2f), death (5f), mind_cast (1f).
sprites/npcs/tariq_khaled_sheet.png
PNG Grid (256x256 / frame)
Row 1: Dr. Tariq idle (4f) + talk (2f). Row 2: Old Khaled idle_tea (4f) + talk (2f).
sprites/enemies/smuggler_sheet.png
PNG Grid (256x256 / frame)
idle (4f), walk (6f), attack_windup_hit (5f), red_attack (4f), stagger (2f), death (4f).
sprites/enemies/ironwing_rifle_sheet.png
PNG Grid (256x256 / frame)
idle_cover (4f), aim (2f), fire (2f), hurt (2f), death (4f).
sprites/intro/slide_01.png → slide_04.png
4 PNGs (1920x1080)
The 4 Opening Intro illustrated slides from Section 8.
sprites/ui/hud_atlas.png
PNG (128x128 icons)
Jashu portrait (Normal + Low HP), Brain/Lucidity icon, Gold Coin, Blue Scarab Shard, Settings Gear, Pause Bars, Jump, Shoot, Sword, Dodge, Craft Wrench, Glowing Cyan Mind/Power Scarab icon, Virtual Joystick ring + knob.
textures/env/dock_stone_pack/
Tileable PNGs (1024x1024)
Wet concrete floor, weathered brick warehouse wall, rusted shipping container, wooden barge deck, dark Egyptian crate.
audio/music/theme_title.ogg
OGG (Looping, ~90 s)
Haunting Egyptian oud + deep sub-bass pulse + soft rain.
audio/music/l1_harbor_explore.ogg
OGG (Looping, ~90 s)
Rainy noir thriller beat with subtle Middle Eastern strings.
audio/music/l1_harbor_combat.ogg
OGG (Looping, ~60 s)
Fast percussive action-chase track (synced tempo with explore track for smooth crossfade).
audio/sfx/core_pack/
WAV (44.1 kHz, mono)
step_wet.wav, jump.wav, wall_run_loop.wav, pistol_shot.wav, pistol_reload.wav, knife_slash.wav, parry_clang.wav, gun_parry_boom.wav, gold_pickup.wav, flashback_hum.wav, ui_click.wav.
more_horiz
3. Milestone 2–3 (Pyramids L5 & Mummy Awakening L17–L20) — Generate Next
Exact File Path (res://assets/...)
Type & Size
Exact Frames / Content Needed
sprites/enemies/mummy_husk_sheet.png
PNG Grid (256x256 / frame)
emerge_wall (4f), shamble (6f), lunge_grab (4f), hurt (2f), death_collapse (5f).
sprites/enemies/mummy_crawler_sheet.png
PNG Grid (256x256 / frame)
crawl (6f), wall_crawl (4f), pounce (4f), death (4f).
sprites/enemies/mummy_khopesh_sheet.png
PNG Grid (256x256 / frame)
idle (4f), march (6f), slash_3hit (6f), red_cleave (4f), stagger (2f), death (5f).
sprites/enemies/scarab_mimic_sheet.png
PNG Grid (128x128 / frame)
chest_disguise (2f), twitch_reveal (3f), swarm_fly (4f), burst (3f).
sprites/bosses/sand_warden_sheet.png
PNG Grid (512x512 / frame)
idle (4f), arm_sweep (6f), sand_tilt_roar (4f), cracked_core (2f), defeat (6f).
sprites/vfx/mind_ghost_sheet.png
PNG Grid (256x256 / frame)
Translucent cyan-gold ancient silhouettes (nesu_nakht, pebek, binem) for Mind-Room replays.
textures/env/pyramid_stone_pack/
Tileable PNGs (1024x1024)
Carved hieroglyph limestone wall, cracked sandstone bridge, gold treasure chest, flickering torch sprite sheet (128x128, 6f), Anubis background statue PNG.
audio/music/tomb_dread.ogg & boss_theme.ogg
OGG (Looping)
Eerie tomb wind + sparse stone percussion (tomb_dread.ogg); driving dramatic Egyptian brass/drums (boss_theme.ogg); eerie underwater drone (mind_room.ogg).
audio/sfx/tomb_pack/
WAV
stone_recall_tap.wav, weight_shift_hum.wav, cold_weld_snap.wav, self_blind_glitch.wav, mummy_groan.wav, scarab_skitter.wav, sand_drain_gate.wav.
more_horiz
14. Master DOs & DON'Ts Bible, Godot Project Tree, and Google Antigravity + MCP Build Protocol
Treat this final section as unbreakable law for every coding session inside Google Antigravity IDE.
1. The Master DOs and DON'Ts Checklist
Area
STRICTLY DO THIS (Required)
STRICTLY DO NOT DO THIS (Forbidden)
Story & Names
Keep Jashu as the ONLY Indian name; use Dr. Tariq, Nour, Kareem, Old Khaled, Captain Rashid and flashback name Nesu-Nakht. Keep all lines in short, sharp plain English.
NEVER rename characters back to Indian names, reveal Old Khaled's secret before Level 40, or write long exposition speeches.
Pacing & Horror
Start in modern Alexandria/Cairo (L1–L4), enter the first pyramid in L5, and wake the mummies in L17–L20. Give every power and crafted gun a real horror downside.
NEVER put overpowered zero-downside guns in the game, spam cheap jump scares, or skip quiet relief camps between horror spikes.tryevidence.com+ 2
2.5D Visuals & HUD
Use Sprite3D / AnimatedSprite3D with alpha_cut = ALPHA_CUT_DISCARD, canvas_items + expand stretch, DisplayServer.get_display_safe_area() HUD margins, ≥56 dp touch buttons, and signal-driven HUD updates.spritecook.ai+ 5
NEVER leave ALPHA_CUT_DISABLED on character sprites (kills shadows), hardcode 1920x1080 pixel coordinates, put HUD elements under phone notches, or poll player HP inside _process().spritecook.ai+ 1
Performance (Latitude 5490 / Android / Web)
Lock Godot 4.7 to the Compatibility renderer from Day 1; keep active lights ≤4 visible per room (8 max cap); batch repeated ruins in MultiMeshInstance3D; test via --rendering-method gl_compatibility; export levels as modular .pck packs.slicker.me+ 3
NEVER enable Forward+, VoxelGI, SDFGI, SSAO, volumetric fog, AreaLight3D textures, or 4096 shadow maps on torches, and never stuff all 60 levels into one giant Web .pck.slicker.me+ 3
Antigravity & Git Hygiene
Build strictly one milestone and one scene at a time; commit Git checkpoints before batch edits; commit *.uid files and ignore .godot/; close unsaved .tscn tabs in Godot before running MCP edits.aiinsighttalks.com+ 2
NEVER paste all 60 levels into one prompt, let agents directly edit .godot/ cache or *.uid files, edit the same unsaved .tscn in Godot and Antigravity at once, or accept unverified code without running a playtest check.aiinsighttalks.com+ 1
more_horiz
2. Locked Godot 4.7 Folder & Autoload Structure
Antigravity must create and obey this exact directory layout so every asset you drop in works immediately:
res://
├── GDD_MASTER.md                  # Copy of this complete Bible
├── STATE.md                       # Living milestone progress log (updated every session)
├── .agents/
│   └── skills/
│       └── godot-jashu-rules/
│           └── SKILL.md           # Concise always-loaded rules for Antigravity
├── autoloads/
│   ├── GameManager.gd             # Season/Level state, Pause, Scene loader
│   ├── SaveManager.gd             # JSON save/load (user://save_slot_1.json)
│   ├── AudioManager.gd            # Crossfade OGG music + pooled WAV SFX
│   ├── DialogueManager.gd         # Plain-English subtitles & portrait bubbles
│   └── CraftingDB.gd              # 4-slot Cold-Weld parts, stats, & recipes
├── resources/
│   ├── tuning_config.tres         # Exported Section 11 physics/combat numbers
│   └── weapons/                   # Individual GunPart .tres resources
├── scenes/
│   ├── player/                    # Jashu.tscn (CharacterBody3D + AnimatedSprite3D)
│   ├── enemies/                   # Smuggler, Rifleman, LinenHusk, Crawler, Khopesh
│   ├── bosses/                    # Boss_01_SandWarden.tscn ... Boss_12
│   ├── interactables/             # Chest, Brazier, WallRunPanel, MindClue, LanePortal
│   └── levels/
│       ├── s1_l01_pier_nine.tscn  # Milestone 1 Vertical Slice
│       └── ...
├── ui/
│   ├── title_screen.tscn
│   ├── intro_sequence.tscn
│   ├── hud_main.tscn              # SafeAreaHUD + Touch Controls + Mini-Map
│   ├── craft_screen.tscn
│   ├── mind_room_hud.tscn
│   ├── pause_menu.tscn
│   ├── death_screen.tscn
│   └── level_complete.tscn
├── shaders/                       # Lightweight GLSL 3.30 / WebGL2 shaders only
└── assets/
├── sprites/                   # Your generated PNG sprite sheets
├── textures/                  # Your generated tileable stone/dock PNGs
└── audio/                     # Your generated OGG music + WAV SFX
3. Google Antigravity IDE + Godot MCP Production Workflow
1.
Connect a Localhost Godot MCP Server: Inside Antigravity (Agent Panel → ... → MCP Servers → View raw config), add a local stdio Godot MCP server (such as @coding-solo/godot-mcp for headless run/debug/scene edits or @yanhuifair/godot-mcp for live editor tools) inside mcp_config.json, setting GODOT_PATH explicitly to your Windows Godot 4.7 .exe path so it never fails with "Godot not found". Keep MCP bound to localhost only and leave unconfigured tools on Ask permission mode.aiinsighttalks.com+ 3
2.
Use Planning Mode + Artifacts: Always run Antigravity in Planning Mode when building a new system or level so it produces a Task List, Implementation Plan, and Walkthrough Artifact for your review before writing files; use Fast Mode only for small single-script tweaks.medium.com
3.
Install a Concise Workspace Skill (.agents/skills/godot-jashu-rules/SKILL.md): Keep the skill description short (respecting Antigravity's shared customization token budget) and encode three hard constraints: Compatibility renderer only, Sprite3D ALPHA_CUT_DISCARD, and Safe-Area signal-driven HUD.antigravity.google
4.
Enforce the 4-Step Verification Loop: Never chain five unverified prompts together. For every single task: (a) scope the prompt to one scene or subsystem (never ask the agent to parse the entire project tree), (b) let the agent run the scene via MCP (run_project + get_debug_output + screenshot check, which sharply improves agent accuracy on Godot tasks), (c) verify zero red errors and smooth 60 FPS on your Latitude 5490, and (d) update STATE.md and commit a Git checkpoint.aiinsighttalks.com+ 2
4. Locked Production Milestones (Build In This Exact Order)
Milestone 1 (Core Engine + Level 1 Vertical Slice): Project settings (Compatibility, 1280x720, canvas_items/expand), Autoloads, Jashu.tscn movement/wall-run/sword/gunplay, hud_main.tscn with Android Safe Area + VirtualJoystick, Title Screen, 4-slide Intro, and playable Level 1: Rain on Pier Nine using placeholder boxes/sprites until you drop in your Milestone 1 PNGs and OGG/WAV files.
Milestone 2 (Investigation & Modern Finale — Levels 2–4): Add Stone Recall, the 3-step Mind-Room scrubber + Mind-Lie detector, and Levels 2–4 (Cairo Museum, Viaduct Chase, Nile Freighter).
Milestone 3 (First Pyramid, Weight Shift & Crafting — Levels 5–8): Enter the Bent Pyramid (Level 5), add Weight Shift, Boss 1 (The Sand Warden), Cold-Weld Gun Crafting (Level 8), Secret Vaults, and Camp Economy.
Milestone 4 (Season 1 Mummy Awakening & Finale — Levels 9–20): Build Aswan/Sinai levels, add the Mummy Roster (Linen Husk, Tomb Crawler, Scarab Mimic, Khopesh Guardian) across Levels 17–20, and ship Season 1 completely on Web, Android, and Windows before starting Season 2's .pck packs!
5. Copy-Paste Starter Prompt for Google Antigravity (Milestone 1, Step 1)
Save this entire report as GDD_MASTER.md inside your Godot 4.7 project root, open Antigravity in Planning Mode, and paste this exact first prompt:
Act as a Senior Godot 4.7 Game Architect building for low-spec hardware (Dell Latitude 5490 Intel UHD 620, Android APK, and HTML5 WebGL2).
Read @GDD_MASTER.md strictly—especially Sections 7, 8, 9, 11, 12, and 14.
Task: Milestone 1, Step 1 ONLY — Project Foundation & Playable Jashu Greybox Test Room.
1.
First output a clear Implementation Plan Artifact before modifying files.
2.
Create the exact folder tree and empty stub Autoloads listed in Section 14.2 (GameManager, SaveManager, AudioManager, DialogueManager, CraftingDB).
3.
Configure project.godot strictly for:
Renderer: gl_compatibility (OpenGL 3.3 / WebGL2)
Window Base Size: 1280x720, Stretch Mode: canvas_items, Aspect: expand, Android sensor_landscape
Clean Input Map matching Section 9.4 (Touch, Keyboard+Mouse, Gamepad).
4.
Create resources/tuning_config.tres holding every exact movement, coyote time (0.10 s), jump buffer (0.10 s), parry (0.20 s), and combat number from Section 11.
5.
Build scenes/player/Jashu.tscn (CharacterBody3D locked to Z = 0.0 foreground / Z = -4.0 background lanes, AnimatedSprite3D configured with ALPHA_CUT_DISCARD and placeholder sprite texture, 2.5D perspective Camera3D at FOV 42°, Z = +11.5 m) with working:
Run, variable Jump (coyote time + jump buffer), Wall-Run + Wall-Kick, Dodge Roll with i-frames
3-hit Sword Slash + Frame-1 Deflect Parry
360° Aim + Pistol Fire (12/36 ammo) + Red-Flash Gun Parry hook
Emits clean signals (health_changed, lucidity_changed, gold_changed, ammo_changed).
6.
Build ui/hud_main.tscn matching Section 9.3 (SafeAreaHUD MarginContainer using DisplayServer.get_display_safe_area(), Top-Left Portrait/Health/Lucidity/Gold/Shards, Top-Center Level Banner, Top-Right Pause/Settings/Mini-Map/Ammo, Bottom-Left VirtualJoystick, Bottom-Right >=56dp Touch Buttons auto-hidden on PC unless touch is detected).
7.
Create a simple greybox test_room.tscn to verify movement, wall-running, shooting, and HUD signals with zero runtime errors, then create STATE.md logging Step 1 complete.
Strict Rules:
Do NOT build Level 1, enemies, or crafting screens yet (those are Step 2).
Do NOT use Forward+, volumetric fog, AreaLight3D textures, or ALPHA_CUT_DISABLED on Sprite3D.
Do NOT touch .godot/ or *.uid files manually.
Sources & References (200)
en.wikipedia.org
[1]
Harem conspiracy - Wikipedia
en.wikipedia.org
[2]
Ramesses III - Wikipedia
en.wikipedia.org
[3]
Substitute king ritual - Wikipedia
siamcostumes.com
[4]
Middle Egyptian - Siam Costumes
seshkemet.weebly.com
[5]
Egyptian Names - 𓏞𓀀 Sesh Kemet Egyptian Scribe 𓆎𓅓𓏏𓊖
scribd.com
[6]
The Great Name Ancient Egyptian Royal Titulary | PDF - Scribd
pubmed.ncbi.nlm.nih.gov
[7]
Revisiting the harem conspiracy and death of Ramesses III - PubMed
dynamic.uoregon.edu
[8]
Definition of Betrayal Trauma Theory - Freyd Dynamics Lab
jjfreyd.com
[9]
About the Research - Jennifer Joy Freyd, PhD.
jashwanth-raj.github.io
[10]
Jashu Raj | Jashvanth Raj | Jraj - Jashwanth Raj Facts
jashuraj.github.io
[11]
jashuraj.github.io
slicker.me
[12]
Godot 4 Rendering Backends: A Technical Comparison
docs.godotengine.org
[13]
Overview of renderers - Godot Docs
badcaps.net
[14]
DELL Latitude 5490 Notebook 5000 Specification for Upgrade or
linode6.cs.luc.edu
[15]
TOP 10 HORROR GAMES IN THE WORLD
medium.com
[16]
Narrative Devices in Horror: Part 3 | by Anna Pimen - Medium
scriptmag.com
[17]
CRAFT: Everything's Connected - Set-up, Payoff and the Twist
9thimpact.com
[18]
32 Best Horror Games (2026), Ranked by Play Style - 9th Impact
studiobinder.com
[19]
20 Best Plot Twist Movies of All Time, Ranked (2027) - StudioBinder
ghostwritingsquad.com
[20]
How to Write a Plot Twist That Feels Earned, With Examples
goquibble.com
[21]
Story Pacing Rules: How to Fix Slow or Rushed Plots - Quibble
moviesupclose.com
[22]
Twists That Don't Work, Featuring Shutter Island - Movies Up Close
writeinspire.com.au
[23]
7 Creative Writing Exercises for Plot Twists - writeinspire
en.wikipedia.org
[24]
Dark (TV series) - Wikipedia
reddit.com
[25]
[SPOILERS S3] What Did You Think of the Introduction Of... : r/DarK
bookbub.com
[26]
Great Time Loop Books to Read for Groundhog Day - BookBub
underthecoversbookblog.com
[27]
9 Best Time Travel Mystery Books That'll Mess With Your Head (In a
reddit.com
[28]
I feel like people really need to start working through their Lost trauma
electricliterature.com
[29]
7 Books About Time Loops - Electric Literature
reddit.com
[30]
We should have is some faith in the writers : r/SeveranceAppleTVPlus
pandaqi.com
[31]
Setup & Payoff | Storytelling | Writing | Pandaqi Tutorials
youtube.com
[32]
20 BEST TREASURE HUNT MOVIES LIKE NATIONAL ... - YouTube
tvtropes.org
[33]
Ancient Tomb - TV Tropes
reddit.com
[34]
Horror books with archaeology and ancient tombs : r/horrorlit - Reddit
archaeoblog.com
[35]
Tag: archaeology tropes - Archaeoblog
reddit.com
[36]
Spatial/Architectural horror books other than House of Leaves?
ign.com
[37]
The Mummy (1999) Flashback Review - IGN
fpangoingpublic.blogspot.com
[38]
Archaeology and Horror - Going Public
core.ac.uk
[39]
Horrorspace: Reading House of Leaves Fred Botting ... - CORE
en.wikipedia.org
[40]
Nubian pyramids - Wikipedia
biblical-archaeology.org
[41]
Serabit el-Khadim – Archaeological Site: History & Finds
en.wikipedia.org
[42]
Heracleion - Wikipedia
pharaonicsvisiontours.com
[43]
Dahshur: The Bent Pyramid, the Red Pyramid and Why the Angle
en.wikipedia.org
[44]
The Vanishing of Ethan Carter - Wikipedia
parallelsuns.com
[45]
Alan Wake 2's Mind Place doesn't work – Ben's Blog
game-scout.app
[46]
Best Detective Games on PS5 & PS4 (2026): 22 Ranked
engadget.com
[47]
Reconstructing crimes in Batman: Arkham Origins - Engadget
gamersheroes.com
[48]
Batman Arkham Origins Guide: Crime Scene Guide - Gamers Heroes
aidancannon.weebly.com
[49]
A Batman: Arkham Origins Retrospective
steamcommunity.com
[50]
Ghid :: The Vanishing of Ethan Carter: Walkthrough Guide
reddit.com
[51]
How would you recreate AW2's investigation mechanic? : r/AlanWake
avclub.com
[52]
Game Theory: This is not a review of Alan Wake 2 - A.V. Club
pcgamer.com
[53]
Prince of Persia: The Lost Crown may not be the game you were
ign.com
[54]
Vahram, the First Immortal Final Boss Guide - Prince of Persia - IGN
tvtropes.org
[55]
Final-Exam Boss - TV Tropes
reddit.com
[56]
What are some metroidvania with great combat? - Reddit
reddit.com
[57]
Are bloodborne and sekiro shadows die twice similar in combat at all?
reddit.com
[58]
Metroid Dread is still a masterpiece and the best entry so far. - Reddit
bigbossbattle.com
[59]
Nine Sols combines a beautiful futuristic setting with deflection
reddit.com
[60]
Aside from Sekiro, which game has the most satisfying parry system?
reddit.com
[61]
It's incredible how many Action RPGs implemented a parry system
reddit.com
[62]
Shadow Complex : r/metroidvania - Reddit
gamedeveloper.com
[63]
A Different Take on Sekiro Shadows Die Twice - Game Developer
reddit.com
[64]
Psycho Mantis' 4th wall break: How could different games use
thepixelempire.net
[65]
Metal Gear Solid (PS) | Psycho Mantis Boss Battle | Landmark Levels
whatculture.com
[66]
10 Video Game Fourth Wall Breaks That Came Out Of NOWHERE
g2a.com
[67]
8 games with modular weapon systems that let you rebuild your
pcgamer.com
[68]
Metro Exodus crafting guide - PC Gamer
reddit.com
[69]
Spec Ops The Line is a great game. It's not perfect, but is ... - Reddit
deadspace.fandom.com
[70]
Dead Space 3 Weapons
tryevidence.com
[71]
Survival Horror 2025: Back in the Mainstream. Who Are the Fans
reddit.com
[72]
Dead space 3 had one of the best weapon crafting system, and I'm
medium.com
[73]
The key to designing an effectively tense survival horror experience
orwellfoundation.com
[74]
Politics and the English Language | The Orwell Foundation
tckpublishing.com
[75]
George Orwell's Six Rules for Writing - TCK Publishing
scribd.com
[76]
Hemingway and The Iceberg | PDF - Scribd
brandonsanderson.com
[77]
A Definitive Guide to Sanderson's Laws of Magic: Lecture Notes #7
alamrafiul.com
[78]
Rules of Magic Systems: Sanderson's Laws and Beyond - Rafiul Alam
brandon-sanderson.fandom.com
[79]
Sanderson's Laws of Magic - Brandon Sanderson Wiki - Fandom
youtube.com
[80]
Conspiracy in the Harem: Was Ramses III Murdered by His Wives?
simple.wikipedia.org
[81]
Ancient Egyptian concept of the soul - Simple Wikipedia
egypt-museum.com
[82]
The Ancient Egyptian concept of the Soul - Egypt Museum
mythology.stackexchange.com
[83]
What were the five parts of the Egyptian soul? - Mythology & Folklore
ancientegyptonline.co.uk
[84]
The Ancient Egyptian Soul
mythopouch.com
[85]
Heart Scarab | Egyptian Mythology & Ancient History Database
vedajyoti.org
[86]
Egypt - Heart Scarab Spell - Book of Dead | VedaJyoti
cojs.org
[87]
Egyptian Curse Figurine, c.1800 BCE
en.wikipedia.org
[88]
Betrayal trauma - Wikipedia
en.wikipedia.org
[89]
Cryptomnesia - Wikipedia
becisions.com
[90]
Cryptomnesia: Definition & Meaning - Center for Behavioral Decisions
moonboon.com
[91]
Egyptian Boy and Girl Names for Babies and Children - Moonboon
tadeebulquran.com
[92]
Islamic Boy Names With Meaning-Muslim Boys ... - TadeebulQuran
arabic-names.com
[93]
100+ Best Unisex/Gender Neutral Arabic Names Starting with A to Z
scribd.com
[94]
Comprehensive Male Arabic Names List | PDF | Muhammad - Scribd
en.wikipedia.org
[95]
Pyramids of Meroë - Wikipedia
nationalgeographic.com
[96]
These mighty pyramids were built by one of Africa's earliest
en.wikipedia.org
[97]
Amduat - Wikipedia
glosaurus.com
[98]
Amduat — Egyptian Mythology - Glosaurus
factum-arte.com
[99]
Amduat - Factum Arte
researchgate.net
[100]
(PDF) Architectural and geotechnical aspects affecting earthquake
powerlisting.fandom.com
[101]
Trait:Overpowered - Superpower Wiki - Fandom
powerlisting.fandom.com
[102]
User blog:IcyPole/O.C: Psyche the Prophesied | Superpower Wiki
powerlisting.fandom.com
[103]
Fanon:Saccadic Motion - Fandom - Superpower Wiki
powerlisting.fandom.com
[104]
Time Stopping - Discuss Everything About Superpower Wiki | Fandom
tvtropes.org
[105]
Characters in MARRIAGE TOXIN - TV Tropes
brandonsanderson.com
[106]
Sanderson's Second Law
en.wikipedia.org
[107]
Kaiser effect (material science) - Wikipedia
commons.und.edu
[108]
Investigation of In-Situ Stresses in Rocks via Acoustic Emission and
physicslabs.colorado.edu
[109]
Piezoelectricity - Physics Demonstrations
ascelibrary.org
[110]
Characteristics of Stress Memory and Acoustic Emission for Siltstone
stacks.cdc.gov
[111]
Stress Determination in Rock Using the Kaiser Effect - CDC Stacks
smstructuralconsultants.netlify.app
[112]
Structural System & Load Path | Hyderabad Guide
hitechconsultingengineers.com
[113]
How a Building Stands: Columns, Beams, Slabs and RCC Explained
knowledgehub.ice.org.uk
[114]
Explainer: Structural load paths - ICE Knowledge Hub
youtube.com
[115]
Stress analysis using photoelasticity | | UPV - YouTube
pmc.ncbi.nlm.nih.gov
[116]
Efference copy/corollary discharge function and targeted cognitive
en.wikipedia.org
[117]
Efference copy - Wikipedia
labo-rnp.com
[118]
Efference copy (von Holst & Mittelstaedt, 1950) - LabO RNP
pmc.ncbi.nlm.nih.gov
[119]
Consistent chronostasis effects across saccade categories imply a
en.wikipedia.org
[120]
Chronostasis - Wikipedia
pubmed.ncbi.nlm.nih.gov
[121]
Efference copy and corollary discharge: implications for thinking and
reddit.com
[122]
Hello, first post here, wanted honest feedback on the art style of my
youtube.com
[123]
Metal Can Weld Itself in Space. No Welding Torch Required.
sankalpclass.co.in
[124]
Chladni Figures and Nodal Lines: Visualizing 2D Standing Waves
tutorgum.com
[125]
Chladni Patterns: How Vibrating Plates Form Nodal Lines - tutorgum
cobble.games
[126]
Balancing Repetition and Variation in Game Design | Fid
iop.uva.nl
[127]
Ancient Egyptians transported pyramid stones over wet sand
writeups.talesfromthetwolands.org
[128]
“Tomb Security in Ancient Egypt from the Predynastic to the Pyramid
youtube.com
[129]
The Basic Principles of Egyptian Sand Mechanics - YouTube
gamefaqs.gamespot.com
[130]
Detective Mode doesn't seem more advanced from a story
goombastomp.com
[131]
Let's Drink to the 25 Best Indie Games of 2019
theguardian.com
[132]
Dagger in Tutankhamun's tomb was made with iron from a meteorite
timesofindia.indiatimes.com
[133]
In 2016, scientists found Tutankhamun's dagger was made from
youtube.com
[134]
King Tut's Dagger Came From Space - YouTube
deadspace3.wiki
[135]
Dead Space 3 Weapon Crafting: Build Your Own Weapons
vixra.org
[136]
The Great Pyramids Internal Acoustic Circuit - viXra.org
gamedeveloper.com
[137]
Gameplay Fundamentals Revisited, Part 2: Building a Pacing Structure
en.wikipedia.org
[138]
Bent Pyramid - Wikipedia
youtube.com
[139]
GRANITE QUARRIES OF ANCIENT EGYPT. SEHEL ISLAND
culturalheritageonline.com
[140]
Thonis-Heracleion - CHO - Cultural Heritage Online
theguardian.com
[141]
Lost cities #6: how Thonis-Heracleion resurfaced ... - The Guardian
theprint.in
[142]
Sudan's forgotten pyramids facing danger from shifting sand dunes
reddit.com
[143]
What are other gaming moments akin to Psycho Mantis reading the
reddit.com
[144]
Possibly my favourite 4th wall break in gaming - Reddit
sofiatopia.org
[145]
ANCIENT EGYPT : The Book of the Hidden Chamber - sofiatopia.org
youtube.com
[146]
The Great Pyramid Is Tuned to 2.3 Hertz. Scientists Just Measured It.
antiquities.bibalex.org
[147]
Papyrus bearing the hours nine to twelve from the Book
britannica.com
[148]
Dahshūr | Pyramid of Sneferu, Red Pyramid, Bent Pyramid | Britannica
en.wikipedia.org
[149]
Construction of the Egyptian pyramids - Wikipedia
amz.hr
[150]
THE BOOK OF THE AMDUAT ON PAPYRUS ZAGREB E-605
sci.news
[151]
Great Pyramid of Giza's Design Naturally Shields It from ... - Sci.News
asiaresearchnews.com
[152]
Secrets of the Great Pyramid's earthquake resistance
caliber.az
[153]
Researchers uncover structural secrets behind Egyptian pyramid's
reddit.com
[154]
The Great Pyramid's Internal Acoustic Circuit : r/AlternativeHistory
svg.com
[155]
The Most Bizarre Boss Fights In Gaming - SVG
en.wikipedia.org
[156]
Duat - Wikipedia
jashwanth-raj.github.io
[157]
Jashwanth Raj | Jashu Raj | Jash Raj | Jashvanth Raj | Jraj
cartlow.com
[158]
Dell Latitude 5490 Laptop Core i5 8th Generation 1.70Ghz, 16GB
bugnet.io
[159]
Fix: Godot Game Looks Different in the Compatibility Renderer (or
docs.summerengine.com
[160]
Tune Performance skill for AI agents - Summer Engine
reddit.com
[161]
four Godot 4 patterns that improved performance on my survivors-like.
strayspark.studio
[162]
Godot 4.7 3D Lighting: AreaLight3D, HDR Output, and Getting
godotengine.org
[163]
Godot 4.7, Lights, Camera, Action!
docs.godotengine.org
[164]
AreaLight3D — Godot Engine (4.7) documentation in English
reddit.com
[165]
I decided to make a browser game, but there is a limit of only 6 light
reddit.com
[166]
Godot's monolithic .pck loading is a real bottleneck for H5/web games
reddit.com
[167]
Height map using Custom Data Layers for my JRPG project - Reddit
pushsquare.com
[168]
Silent Hill 2: All Memos Locations - Push Square
spritecook.ai
[169]
HD-2D and 2.5D pixel art with billboard sprites, shadows and tilt-shift
godotplayground.com
[170]
Sprites in 3D: Godot 3D example | Godot Playground
docs.godotengine.org
[171]
Label3D — Godot Engine (4.4) documentation in English
docs.godotengine.org
[172]
SpriteBase3D — Godot Engine (3.3) documentation in English
skillsdirectory.com
[173]
Game Ui Ux (Grade A) - Claude Skill - Skills Directory
docs.godotengine.org
[174]
VirtualJoystick — Godot Engine (4.7) documentation in English
m2.material.io
[175]
Touch Target - Material Design
docs.godotengine.org
[176]
Multiple resolutions — Godot Engine (3.4) documentation in English
thegodotbarn.com
[177]
Questions / Godot 4 and supporting multiple resolutions
github.com
[178]
Use the canvas_items (formerly 2d ) stretch mode by default in new
reddit.com
[179]
Safe area not working on Android : r/godot - Reddit
docs.godotengine.org
[180]
Creating applications - Godot Docs
github.com
[181]
GitHub - AlparslanSemiz/godot-mobile-template: Production-ready
github.com
[182]
Add a built-in way to keep all controls within the display safe area
gamedevsuperpowers.com
[183]
Coyote time: A grace period after you leave the ledge
mekaigames.com
[184]
Coyote time and jump buffering: platformer controls in Godot 4
spritecook.ai
[185]
Coyote time, jump buffering and corner correction for 2D platformers
sharik.fr
[186]
Coyote Time & Jump Buffering in Godot 4 (With Code) | Game Feel
reddit.com
[187]
The Truth About Sekiro Parry Frames (spoiler: it's not a "generous 30"!)
steamcommunity.com
[188]
Input delay makes me feel bad to play this game :: Sekiro
sekiroshadowsdietwice.wiki.fextralife.com
[189]
Deflection | Sekiro Shadows Die Twice
sharik.fr
[190]
Game Feel Checklist for Godot 4: 12 Fixes by Impact
docs.godotengine.org
[191]
Importing audio samples - Godot Docs
docs.godotengine.org
[192]
Importing audio samples - Godot Docs
aiinsighttalks.com
[193]
How to Connect Claude to Godot 4 (2027) - AI Insight Talks
skillsdirectory.com
[194]
Game Technical Director (Grade A) - Claude Skill - Skills Directory
skillsdirectory.com
[195]
Game Start (Grade B) - Claude Skill - Skills Directory
antigravity.google
[196]
MCP | Google Antigravity Docs
github.com
[197]
yanhuifair/Godot-MCP - GitHub
medium.com
[198]
Tutorial : Getting Started with Google Antigravity - Medium
antigravity.google
[199]
Agent skills | Google Antigravity Docs
raw.githubusercontent.com
[200]
Evaluating Agentic Capabilities Through Game Development - GitHub
Report unsafe content
