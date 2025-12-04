# PRD_v2 – Elemental Convergence TD  
*A mobile tower-defense game built with Godot. Updated for the new 3-tier fusion system.*

---

# **1. Overview**

## **1.1 Product Summary**
Elemental Convergence is a mobile tower-defense game built on Godot where players construct elemental towers, upgrade them, and fuse them into higher-tier structures. The game features a **strict three-tier fusion system**:

- **Tier 1** base towers (Fire, Water, Earth)  
- **Tier 2** fusion towers (Steam, Mud, Lava)  
- **Tier 3** advanced fusions (Tar, Quagmire, Magma Burst)  

Fusion requires towers to be of the **same tier** and **same level**, creating a deep strategic layer. Players manage resources, defeat elemental waves, and survive boss encounters to earn essences required for advanced fusions.

The game focuses on strategy depth, replayability, and clean, readable mobile gameplay.

---

# **2. Game Pillars**

1. **Strategic Depth**  
2. **Replayability**  
3. **Skill Expression**  
4. **Mobile-Friendly**  

---

# **3. Core Gameplay Loop**

1. Build Tier 1 towers  
2. Earn gold from waves  
3. Upgrade to Lv3 → unlock Tier 1 fusion  
4. Fuse to Tier 2  
5. Upgrade Tier 2 to Lv6 → unlock Tier 2 fusion  
6. Fuse to Tier 3  
7. Survive 40–50 waves  
8. Optional endless mode  

---

# **4. Game Systems**

---

# **4.1 Element System**

## **Tier 1 Elements**
- **Fire** – Burn DPS  
- **Water** – Slow & splash  
- **Earth** – Impact, armor break, stun chance  

### **Elemental Weakness Table**

| Attack → Defense | Fire | Water | Earth |
|------------------|------|-------|-------|
| **Fire**         | 1.0x | 0.8x  | 1.2x  |
| **Water**        | 1.2x | 1.0x  | 0.8x  |
| **Earth**        | 0.8x | 1.2x  | 1.0x  |

---

# **4.2 Tower System**

## **4.2.1 Tier Structure**

### **Tier 1 Towers**
- Fire Tower  
- Water Tower  
- Earth Tower  

Upgrade to **Level 3** → eligible for fusion.

---

### **Tier 2 Towers (Fusion of Tier 1)**

| Fusion | Tier 2 | Description |
|--------|--------|-------------|
| Fire + Water | **Steam Tower** | AoE slow + heat DoT |
| Water + Earth | **Mud Tower** | Heavy slow + root chance |
| Fire + Earth | **Lava Tower** | Burst AoE + burn |

Tier 2 towers upgrade to **Lv6** → eligible for Tier 3 fusion.

---

### **Tier 3 Towers (Fusion of Tier 2)**

| Fusion | Tier 3 | Description |
|--------|--------|-------------|
| Lava + Mud | **Tar Tower** | Sticky fire: slow + stacking burn |
| Mud + Steam | **Quagmire Tower** | Extreme CC: roots + massive slow aura |
| Steam + Lava | **Magma Burst Tower** | Massive explosions + heavy DoT |

Tier 3 towers upgrade to **Lv10**.

---

## **4.2.2 Fusion Rules**

- Two towers must be the **same tier**  
- Two towers must be the **same level**  
- Fusion requires **essences** appropriate to fusion  
- Fusion destroys the two original towers  
- New tower spawns between the fused towers  
- UI preview shows result + essence cost  

---

## **4.2.3 Upgrade Progression**

### **Tier 1**
- Lv1 → Lv2 → Lv3 (fusion unlock)

### **Tier 2**
- Lv3 → Lv4 → Lv5 → Lv6 (fusion unlock)

### **Tier 3**
- Lv6 → Lv7–Lv10  

---

## **4.2.4 Upgrade Cost Formula**

```
upgrade_cost = base_cost * (level ^ 1.5)
```

---

# **4.3 Resource System**

## **Gold**
- Earned by killing enemies  
- Used for building + upgrading towers  

## **Element Essence**
Types:
- Fire Essence  
- Water Essence  
- Earth Essence  

### **Usage**
- Tier 1 fusion: 1 essence per element used  
- Tier 2 fusion: 2 essences matching elements used  

### **Sources**
- Boss waves  
- Rare drops from elites  

---

# **4.4 Enemy System**

## **4.4.1 Enemy Types**
- Normal  
- Fast  
- Swarm  
- Tank  
- Regenerating  
- Shielded  

## **4.4.2 Enemy Elements**
Fire / Water / Earth enemies follow weakness table.

## **4.4.3 Boss Waves**
Every **10 waves**:
- Elemental Guardian  
- High HP  
- Special aura  
- Drops essence bundle  

---

# **4.5 Level Design**

- Path2D movement  
- TileMap build zones  
- 1–3 possible paths  
- Scaling formula:  
```
enemy_hp = base_hp * (1.15 ^ wave)
```  

---

# **4.6 UI / UX**

## **HUD**
- Gold  
- Essence counters  
- Wave counter  
- Tower shop  

## **Tower Panel**
- Stats  
- Tier  
- Level  
- DPS  
- "Fusion Ready" badge  

## **Fusion UI**
- Highlight valid towers  
- Show fusion result preview  
- Show essence cost  
- Confirm button  

---

# **4.7 Visual & Audio Direction**

- Stylized 2D visuals  
- Clear elemental colors  
- Readable projectiles  
- Unique FX for each tower tier  

### **Audio**
- SFX per attack type  
- Fusion SFX  
- Boss warning sound  

---

# **4.8 Technical Requirements**

## **Engine**
Godot 4.x (GDScript recommended)

## **Folder Structure**
```
/scenes
    /towers/t1
    /towers/t2
    /towers/t3
    /enemies
    /ui
    /levels
/scripts
    TowerBase.gd
    FusionManager.gd
    ResourceManager.gd
    WaveManager.gd
    EnemyBase.gd
/assets
```

## **Performance**
- 60 FPS  
- Object pooling  
- Lightweight FX  

---

# **5. Progression Structure**

| Wave Range | Unlock |
|------------|--------|
| 1–10 | Tier 1 only |
| 10 | Tier 1 fusion unlocked |
| 10–20 | Tier 2 gameplay |
| 20 | Tier 2 fusion available |
| 25–40 | Tier 3 gameplay |
| 30 | Earliest Tier 3 fusion |
| 40+ | Endless mode optional |

---

# **6. Success Metrics**

- % of players reach wave 20  
- % of players create tier 2  
- % of players create tier 3  
- Build diversity  
- Tower balance  

---

# **7. Future Expansion**

- New elements: Light, Shadow  
- Hero units  
- Multi-map campaign  
- Co-op race mode  
- Seasonal modifiers  

---

# **End of PRD_v2**
