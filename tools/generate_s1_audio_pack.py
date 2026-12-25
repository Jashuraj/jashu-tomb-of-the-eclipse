#!/usr/bin/env python3
"""Generate original Season 1 ambience and SFX for JASHU: TOMB OF THE ECLIPSE.
Requires Python 3.10+, NumPy and FFmpeg with libvorbis. Run from project root.
"""
import argparse, json, math, shutil, subprocess, wave
from pathlib import Path
import numpy as np

SR=48000
AMBIENCES=[
("l03_metro_viaduct_night","Cairo Metro Viaduct","Concrete wind, distant rail resonance, electrical hum and train wash.",58,.18,.72),
("l04_nile_auction_ship","Nile Auction Ship","Nile water slap, timber hull creak and rigging tension.",42,.30,.68),
("l05_bent_pyramid_passage","Bent Pyramid Passage","Close limestone room tone, sand trickle and subterranean pressure.",36,.12,.86),
("l06_sand_warden_arena","Sand Warden Arena","Sub-bass stone resonance and restrained supernatural pulse; no mummy voice.",31,.10,.90),
("l07_red_dust_workbench","Red Dust Workbench","Dry wind, ember crackle and metal-tool camp ambience.",53,.25,.58),
("l08_red_pyramid_degrees","Red Pyramid","Hot desert air, shifting sand and distant masonry groan.",39,.18,.80),
("l09_aswan_unfinished_obelisk","Aswan Unfinished Obelisk","Granite quarry, crane strain, stone resonance and hot wind.",47,.22,.70),
("l10_gunship_rig_arena","Gunship Rig Arena","Rotor wash, turbine whine, flyby movement and quarry wind.",64,.28,.78),
("l11_pink_granite_barge","Pink Granite Barge","Nile current, barge hull knocks and deck vibration.",45,.28,.76),
("l12_granite_prison","Granite Prison","Cold stone reverb, distant chain movement and yard ambience.",34,.15,.84),
("l13_sinai_forest_of_stones","Sinai Forest of Stones","Open ridge wind, dry brush and campfire tail.",51,.20,.66),
("l14_turquoise_mines","Turquoise Mines","Mine air, mineral resonance, distant drip and turquoise shimmer.",40,.12,.82),
("l15_inner_turquoise_shrine","Inner Turquoise Shrine","Sacred chamber resonance, mineral overtones and relic vibration.",29,.10,.90),
("l16_oath_stone_summit","Oath Stone Summit","High summit wind, low stone drone and eclipse-like tension.",26,.24,.88),
]
SFX=[
("player_footstep_stone","player",.34,118,-28,.48,.34,"Stone/limestone footstep; randomize pitch ±5%.","L03-L16"),
("player_footstep_sand","player",.38,82,-22,.82,.12,"Dry sand and loose grit footstep.","L05-L16"),
("player_footstep_wood","player",.32,145,-42,.45,.30,"Nile barge timber footstep.","L04,L11"),
("player_footstep_metal","player",.28,180,-70,.36,.45,"Metal catwalk/rig footstep.","L03,L09,L10"),
("player_jump_takeoff","player",.48,210,90,.38,.25,"Cloth-and-air jump takeoff.","L03-L16"),
("player_land_stone","player",.50,92,-32,.72,.32,"Weighty stone landing with grit.","L03-L16"),
("player_land_sand","player",.52,68,-22,.88,.18,"Soft sand landing with grit burst.","L05,L08,L13,L16"),
("player_slide_grit","player",.72,160,-105,.92,.10,"Short gritty slide/mantle finish.","L03,L05,L08,L09,L14-L16"),
("player_ledge_catch","player",.56,245,-120,.58,.35,"Hands catch stone lip: cloth snap and palm impact.","L03-L16"),
("player_mantle","player",.64,135,60,.55,.28,"Pull-up/mantle effort, cloth and boot scrape.","L03-L16"),
("player_damage_impact","player",.44,74,-46,.76,.25,"Non-gory body hit.","L03-L16"),
("player_breath_exertion","player",.90,165,-55,.84,.08,"Short exertion breath texture; do not loop constantly.","L03-L16"),
("traversal_chain_swing","traversal",.92,620,-260,.52,.28,"Chain lift and metallic swing.","L03,L04,L09,L10"),
("traversal_rope_tension","traversal",.82,250,130,.35,.42,"Cable/rope tension groan.","L03,L04,L09,L10"),
("traversal_stone_drag","traversal",1.25,84,-24,.92,.22,"Large limestone block scrape/drag.","L05,L14-L16"),
("mechanism_lever_pull","mechanism",.76,320,-145,.62,.42,"Hand lever clank, ratchet and end-stop.","L03-L16"),
("mechanism_gate_rumble","mechanism",1.65,52,-26,.78,.48,"Heavy stone/iron gate opening.","L03-L16"),
("mechanism_glyph_rotate","mechanism",.82,440,185,.36,.44,"Stone glyph wheel and ceramic clicks.","L04,L14"),
("mechanism_glyph_lock","mechanism",.62,720,220,.20,.58,"Puzzle correct-alignment confirmation.","L04,L14"),
("power_weight_shift","power",1.20,92,150,.40,.48,"Weight Shift pressure-wave thrum.","L05"),
("power_cold_weld","power",1.30,900,-420,.28,.42,"Cold-Weld metallic frost shimmer and lock click.","L07"),
("pickup_scarab_shard","pickup",1.05,560,360,.18,.55,"Heart Scarab shard resonance, not a coin.","L04,L08,L14,L15"),
("pickup_relic_coin","pickup",.42,1060,360,.12,.42,"Brief small relic pickup.","All"),
("combat_blade_whoosh","combat",.44,330,-210,.42,.25,"Fast clean blade swing.","L03-L16"),
("combat_blade_impact","combat",.52,118,-40,.70,.38,"Non-gory armor/stone contact.","L03-L16"),
("combat_pistol_shot","combat",.40,150,-95,.78,.44,"Stylized compact pistol shot.","L03-L13"),
("combat_bullet_ricochet","combat",.76,1220,740,.28,.26,"Metal/stone ricochet ping.","L03-L13"),
("combat_shield_block","combat",.48,390,-190,.34,.62,"Shield clang and damped impact.","L03-L05,L08-L13"),
("combat_explosion_heavy","combat",2.10,48,-42,.92,.40,"Heavy blast with sub hit and rolling debris.","L08-L10,L16"),
("enemy_scarab_skitter","enemy",.88,1450,-760,.88,.08,"Dry multi-leg scarab cluster; short spatial bursts.","L05-L09,L13"),
("enemy_sand_warden_roar","enemy",2.20,63,-34,.70,.45,"Stone-and-sand boss roar, no words.","L06"),
("enemy_linen_husk_emerge","enemy",1.55,180,-85,.88,.20,"Wrappings drag, grit falls, nonverbal reveal.","L14"),
("enemy_tomb_crawler_hiss","enemy",1.10,520,-270,.92,.10,"Dry chitin scrape and hiss.","L15-L16"),
("enemy_khopesh_sweep","enemy",.66,720,-350,.44,.30,"Ancient blade sweep and metal ring.","L15-L16"),
("enemy_boss_kareem_swing","enemy",.50,270,-110,.42,.38,"Controlled human-scale duel swing.","L16"),
("enemy_boss_rashid_surrender","enemy",.82,360,-280,.30,.42,"Weapons disarm/drop and settle; not a death cue.","L12,L16"),
("environment_crane_chain_load","environment",1.60,185,-70,.65,.52,"Quarry crane takes load: cable and stone strain.","L09,L10"),
("environment_steam_vent","environment",1.35,1250,-600,.94,.05,"Short pressure steam vent hiss.","L03,L05,L09"),
("environment_falling_stone","environment",1.10,135,-95,.90,.24,"Single falling rock and impact.","L05,L08-L16"),
("environment_collapse_rumble","environment",3.00,38,-20,.94,.55,"Layered cave collapse and debris tail.","L10,L11,L16"),
("environment_sand_gust","environment",2.30,92,40,.96,.08,"Wide desert sand gust.","L05-L09,L13,L16"),
("environment_gunship_engine_pass","environment",2.80,82,310,.76,.44,"Gunship turbine/rotor flyby.","L10"),
("story_oath_stone_three_knocks","story",3.80,170,-12,.10,.48,"Exactly three isolated stone knocks; L16 Oath Stone only.","L16 ONLY"),
("story_memory_reveal_stinger","story",2.10,420,310,.30,.48,"False-memory reveal pulse and glassy reversal.","L11"),
("story_finale_cliffhanger_stinger","story",3.60,55,210,.30,.62,"Season finale low impact and unresolved high harmonic.","L16"),
("ui_checkpoint_activate","ui",.68,660,220,.16,.42,"Soft two-part checkpoint confirmation.","All"),
("ui_objective_complete","ui",.82,520,260,.18,.46,"Subtle objective-complete cue.","All"),
("story_tea_pour_cup","story",1.65,690,-360,.56,.20,"Ceramic cup pour with unsettling undertone.","L13"),
("story_eclipse_vision_shimmer","story",2.45,390,520,.34,.42,"Restrained golden-cup/eclipse vision shimmer.","L13"),
("environment_quarry_turret_lock","environment",1.05,820,260,.30,.38,"Turret servo lock; warning before firing.","L09"),
]

def envelope(n,attack=.01,release=.2):
    x=np.ones(n,dtype=np.float32); a=min(n//2,max(1,int(attack*SR))); r=min(n//2,max(1,int(release*SR)))
    x[:a]=np.linspace(0,1,a,endpoint=False); x[-r:]=np.linspace(1,0,r); return x

def tone(n,f0,f1,amp=.5,kind="sine"):
    t=np.arange(n,dtype=np.float32)/SR; f0=max(1.,f0); f1=max(1.,f1)
    ph=2*np.pi*np.cumsum(f0*(f1/f0)**(t/max(t[-1] if n>1 else 1/SR,1/SR)))/SR
    p=(ph/(2*np.pi))%1
    if kind=="saw": y=2*p-1
    elif kind=="tri": y=2*np.abs(2*p-1)-1
    elif kind=="square": y=np.sign(np.sin(ph))
    else: y=np.sin(ph)
    return (y*amp).astype(np.float32)

def noise(n,seed,color="white"):
    rng=np.random.default_rng(seed); x=rng.normal(0,1,n).astype(np.float32)
    X=np.fft.rfft(x); f=np.fft.rfftfreq(n,1/SR)
    if color=="pink": X/=np.sqrt(np.maximum(f,12.))
    elif color=="brown": X/=np.maximum(f,8.)
    elif color=="bright": X*=np.sqrt(np.maximum(f,30.))
    x=np.fft.irfft(X,n).astype(np.float32); return x/(np.max(np.abs(x))+1e-9)

def norm(x,peak=.8): return np.clip(x*peak/(np.max(np.abs(x))+1e-9),-.98,.98)

def stereo(x,seed):
    decor=noise(len(x),seed,"pink")*.002
    return np.stack([x+decor,x-decor],axis=1)

def echo(x,delay=.10,decay=.2,repeats=3):
    y=x.copy(); d=int(delay*SR)
    for k in range(1,repeats+1):
        s=d*k
        if s<len(x): y[s:]+=x[:-s]*(decay**k)
    return y

def sfx(spec,seed):
    name,cat,dur,f,sweep,nmix,body,_,_=spec; n=int(SR*dur); t=np.arange(n,dtype=np.float32)/SR; e=envelope(n,.003 if dur<1 else .012,max(.06,dur*.30))
    if name.startswith("player_footstep"):
        y=noise(n,seed,"brown")*.58*np.exp(-t*22)+tone(n,f,f*.58,.34)*np.exp(-t*18)+noise(n,seed+1,"bright")*.14*np.exp(-t*11)
    elif "three_knocks" in name:
        y=np.zeros(n,dtype=np.float32)
        for i,at in enumerate([.18,1.27,2.38]):
            st=int(at*SR); ln=min(int(.48*SR),n-st); tt=np.arange(ln)/SR
            hit=(.72*np.sin(2*np.pi*f*tt)+.18*np.sin(2*np.pi*f*2.73*tt))*np.exp(-tt*9)+noise(ln,seed+i,"brown")*.20*np.exp(-tt*16)
            y[st:st+ln]+=hit
        y=echo(y,.16,.20,4)
    elif cat in ("mechanism","environment"):
        y=(nmix*noise(n,seed,"brown")*.66+body*tone(n,f,max(35,f+sweep),.72,"saw")+.24*noise(n,seed+1,"bright")+.25*tone(n,f*2.1,max(90,f*2.1+sweep*.5),.20))*np.exp(-t*(3 if dur>1 else 8.5))
        y=echo(y,.075,.18,3)
    elif cat in ("power","pickup","ui","story"):
        y=(tone(n,f,max(40,f+sweep),.42)+tone(n,f*1.503,max(45,f*1.503+sweep*.7),.24,"tri")+tone(n,f*2.01,max(50,f*2.01+sweep),.13))*e+noise(n,seed,"bright")*nmix*.17*e
        y=echo(y,.095,.22,4)
    elif cat=="enemy":
        y=(tone(n,f,max(25,f+sweep),.65,"saw")*.34+tone(n,max(25,f*.48),max(24,f*.32),.55)*.42+noise(n,seed,"brown")*nmix*.65+noise(n,seed+1,"bright")*.18)*e
        y=echo(y,.12,.22,3)
    elif cat=="combat":
        y=noise(n,seed,"bright")*nmix*.75+tone(n,max(28,f*.62),max(25,f*.34),.85)*body+tone(n,f*2.7,max(75,f*1.5),.22)*.22
        y=y*e
        if "explosion" in name: y=echo(y,.19,.31,5)
    else:
        y=(noise(n,seed,"pink")*.7+noise(n,seed+2,"bright")*.22+tone(n,f,max(30,f+sweep),.1))*e
    if cat in ("player","combat","enemy") and name!="player_breath_exertion": y+=noise(n,seed+77,"bright")*.16*np.exp(-t*40)
    return stereo(norm(y,.74),seed+101)

def ambience(spec,seed,seconds):
    name,place,desc,base,movement,air=spec; n=int(SR*seconds); t=np.arange(n,dtype=np.float32)/SR
    y=noise(n,seed,"pink")*air*.23+noise(n,seed+1,"brown")*.22+tone(n,base,base*1.012,.20)*( .76+.24*np.sin(2*np.pi*3*t/seconds+1.3))+tone(n,base*1.5,base*1.5,.09)*( .70+.30*np.sin(2*np.pi*t/seconds))+tone(n,base*2.02,base*2.02,.055,"tri")
    if any(x in name for x in ("metro","gunship")): y+=tone(n,base*3,base*3.5,movement*.10,"saw")*(.60+.40*np.sin(2*np.pi*t/seconds))+noise(n,seed+9,"bright")*movement*.10
    elif any(x in name for x in ("nile","barge","auction")):
        sw=.5+.5*np.sin(2*np.pi*2*t/seconds+.7); y+=noise(n,seed+9,"brown")*movement*.28*sw+tone(n,base*4,base*3.2,.035)*sw
    elif any(x in name for x in ("pyramid","warden","passage")): y+=noise(n,seed+4,"brown")*movement*.17+tone(n,base*.5,base*.53,.08)
    elif any(x in name for x in ("workbench","sinai")): y+=noise(n,seed+9,"bright")*movement*.23+tone(n,base*5,base*5,.026)*(.5+.5*np.sin(2*np.pi*3*t/seconds))
    elif any(x in name for x in ("quarry","obelisk")): y+=tone(n,base*2.5,base*2.9,movement*.14,"saw")+noise(n,seed+4,"brown")*.18
    elif "prison" in name: y+=tone(n,base*6,base*5.92,.045)+noise(n,seed+4,"brown")*movement*.14
    elif any(x in name for x in ("mine","shrine")): y+=tone(n,base*4.01,base*4.03,.07)+tone(n,base*6.01,base*6.02,.035)+noise(n,seed+9,"pink")*movement*.12
    elif "summit" in name: y+=noise(n,seed+9,"bright")*movement*.26+tone(n,base*2.01,base*2.01,.07)
    fade=int(.6*SR); w=np.linspace(0,1,fade,dtype=np.float32); blend=y[:fade]*(1-w)+y[-fade:]*w; y[:fade]=blend; y[-fade:]=blend
    return stereo(norm(y,.42),seed+200)

def write_wav(p,a):
    pcm=np.asarray(np.clip(a,-1,1)*32767,dtype=np.int16)
    with wave.open(str(p),"wb") as w: w.setnchannels(2); w.setsampwidth(2); w.setframerate(SR); w.writeframes(pcm.tobytes())

def encode(src,dst):
    ff=shutil.which("ffmpeg")
    if not ff: raise RuntimeError("Install FFmpeg with libvorbis.")
    subprocess.run([ff,"-y","-v","error","-i",str(src),"-c:a","libvorbis","-q:a","5","-ar",str(SR),str(dst)],check=True)

def main():
    ap=argparse.ArgumentParser(); ap.add_argument("--out",default="assets/audio/generated_s1"); ap.add_argument("--ambience-seconds",type=float,default=22.); ap.add_argument("--keep-wav",action="store_true"); a=ap.parse_args()
    out=Path(a.out).resolve(); amb=out/"ambience"; sfxdir=out/"sfx"; amb.mkdir(parents=True,exist_ok=True); sfxdir.mkdir(parents=True,exist_ok=True)
    manifest={"pack":"JASHU Season 1 Original Audio Starter Pack","sample_rate":SR,"channels":2,"format":"OGG Vorbis q5","assets":[]}
    for i,sp in enumerate(AMBIENCES):
        name,place,desc,*_=sp; tmp=amb/(name+".tmp.wav"); dst=amb/(name+".ogg"); write_wav(tmp,ambience(sp,800+i,a.ambience_seconds)); encode(tmp,dst)
        if not a.keep_wav: tmp.unlink(missing_ok=True)
        manifest["assets"].append({"path":str(dst.relative_to(out)).replace("\\","/"),"type":"looping_ambience","level":f"L{i+3:02d}","description":desc,"loop":True,"spatial":False})
        print("AMB",dst.name,dst.stat().st_size)
    for i,sp in enumerate(SFX):
        name,cat,dur,f,sweep,nmix,body,usage,levels=sp; tmp=sfxdir/(name+".tmp.wav"); dst=sfxdir/(name+".ogg"); write_wav(tmp,sfx(sp,1600+i)); encode(tmp,dst)
        if not a.keep_wav: tmp.unlink(missing_ok=True)
        manifest["assets"].append({"path":str(dst.relative_to(out)).replace("\\","/"),"type":"one_shot_sfx","category":cat,"suggested_levels":levels,"description":usage,"loop":False,"spatial":cat not in ("ui","story")})
        print("SFX",dst.name,dst.stat().st_size)
    (out/"AUDIO_MANIFEST.json").write_text(json.dumps(manifest,indent=2),encoding="utf-8")
    (out/"README_IMPORT.md").write_text("# JASHU Season 1 Audio Starter Pack\\n\\nOriginal procedural 48 kHz stereo OGG. Ambience loops are under ambience/; one-shots under sfx/. See AUDIO_MANIFEST.json.\\n\\nUse the L16-only story_oath_stone_three_knocks.ogg only for the Oath Stone echo. Never use it for Crate 09. Preserve existing L01/L02 audio. This pack is not final orchestral music, recorded Foley or VO.\\n",encoding="utf-8")
    print(f"DONE {len(AMBIENCES)} ambience + {len(SFX)} SFX -> {out}")
if __name__=="__main__": main()
