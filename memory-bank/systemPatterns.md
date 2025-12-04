# System Patterns

## Tower System Architecture

### Base Class Pattern
All towers extend `TowerBase` which provides:
- Targeting logic (furthest enemy along path)
- Upgrade system
- Fusion eligibility tracking
- Range detection via Area2D
- DPS calculation

### Tower Tiers
```
Tier 1 (Lv 1-3): Fire, Water, Earth
    ↓ Fusion at Lv 3
Tier 2 (Lv 3-6): Steam, Mud, Lava
    ↓ Fusion at Lv 6
Tier 3 (Lv 6-10): Tar, Quagmire, Magma Burst
```

### Fusion Recipes
```gdscript
# Tier 1 → Tier 2
Fire + Water = Steam
Water + Earth = Mud
Fire + Earth = Lava

# Tier 2 → Tier 3
Lava + Mud = Tar
Mud + Steam = Quagmire
Steam + Lava = Magma Burst
```

## Enemy System Architecture

### Base Class Pattern
All enemies extend `EnemyBase` which provides:
- Path following via Curve2D
- Health and damage system
- Status effect handling (burn, slow, stun, root)
- Elemental weakness calculation
- Death and reward logic

### Enemy Types
- Normal: Balanced stats
- Fast: Low HP, high speed
- Swarm: Very low HP, spawns in groups
- Tank: High HP, slow
- Regenerating: Heals over time
- Shielded: Damage reduction while shield active

## Resource System

### Gold
- Starting: 500
- Earned: Enemy kills, wave bonuses
- Spent: Tower building, upgrades

### Essences
- Fire, Water, Earth
- Sources: Boss drops, elite drops (8% chance)
- Usage: Fusion requirements

## Wave System

### Wave Composition
- Base enemies per wave: 8
- Scaling: +2 enemies per wave
- Cap: 50 enemies max
- Boss waves: Every 10 waves

### Difficulty Scaling
```gdscript
enemy_hp = base_hp * pow(1.15, wave - 1)
```

## UI Patterns

### HUD
- Top bar: Gold, essences, wave counter
- Bottom right: Tower shop
- Lives display

### Tower Panel
- Shows selected tower stats
- Upgrade/Sell/Fuse buttons
- Fusion ready indicator

### Fusion UI
- Preview of fusion result
- Essence cost display
- Confirm/Cancel buttons

