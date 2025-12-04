# Elemental Convergence TD

A mobile tower-defense game built with **Godot 4.x** featuring a unique **3-tier elemental fusion system**.

![Godot 4.x](https://img.shields.io/badge/Godot-4.x-478cbf)
![License](https://img.shields.io/badge/license-MIT-green)

## 🎮 Features

- **9 Unique Towers** across 3 tiers with distinct abilities
- **Elemental Fusion System** - Combine towers to create powerful hybrids
- **6 Enemy Types** with elemental variants
- **Boss Waves** every 10 waves with essence rewards
- **Strategic Depth** through element matchups and fusion paths

## 🏰 Tower System

### Tier 1 - Basic Elements
| Tower | Cost | Ability |
|-------|------|---------|
| 🔥 Fire | 100g | Burn DPS |
| 💧 Water | 100g | Slow + Splash |
| 🪨 Earth | 120g | Impact + Stun chance |

### Tier 2 - Fusions (requires Lv3 towers + essences)
| Fusion | Result | Ability |
|--------|--------|---------|
| Fire + Water | ☁️ Steam | AoE slow + Heat DoT |
| Water + Earth | 🟤 Mud | Heavy slow + Root chance |
| Fire + Earth | 🌋 Lava | Burst AoE + Burn |

### Tier 3 - Advanced Fusions (requires Lv6 towers + essences)
| Fusion | Result | Ability |
|--------|--------|---------|
| Lava + Mud | 🛢️ Tar | Sticky fire: Slow + Stacking burn |
| Mud + Steam | 🌊 Quagmire | Extreme CC: Roots + Massive slow aura |
| Steam + Lava | 💥 Magma Burst | Massive explosions + Heavy DoT |

## 👾 Enemies

| Type | HP | Speed | Special |
|------|-----|-------|---------|
| Normal | Medium | Medium | Balanced |
| Fast | Low | High | Quick movement |
| Swarm | Very Low | Medium | Spawns in groups |
| Tank | Very High | Slow | Tough to kill |
| Regenerating | Medium | Slow | Heals over time |
| Shielded | Medium | Slow | Damage reduction |

## 🎯 Elemental Matchups

| Attack → Defense | Fire | Water | Earth |
|------------------|------|-------|-------|
| **Fire** | 1.0x | 0.8x | 1.2x |
| **Water** | 1.2x | 1.0x | 0.8x |
| **Earth** | 0.8x | 1.2x | 1.0x |

## 🚀 Getting Started

1. **Open in Godot 4.x** (4.3+ recommended)
2. **Run the project** - Main scene is `scenes/main/Main.tscn`
3. **Build towers** using the shop (bottom right)
4. **Start waves** by clicking "START WAVE"
5. **Upgrade and fuse** to create powerful combinations!

## 🎮 Controls

- **Left Click** - Select/Place towers
- **Right Click / Esc** - Cancel placement
- **Tower Shop** - Click tower buttons to start placement
- **Tower Panel** - Click tower to see stats, upgrade, or fuse

## 📁 Project Structure

```
/scenes
    /towers/t1/     # Fire, Water, Earth towers
    /towers/t2/     # Steam, Mud, Lava towers
    /towers/t3/     # Tar, Quagmire, Magma Burst towers
    /enemies/       # All 6 enemy types
    /projectiles/   # Fire, Water, Earth projectiles
    /ui/            # HUD, TowerPanel, FusionUI
    /levels/        # Level1 with path and build zones
    /main/          # Main game scene
/scripts
    /towers/        # TowerBase + tier-specific
    /enemies/       # EnemyBase + type-specific
    /managers/      # ResourceManager, FusionManager, WaveManager
    /ui/            # UI controllers
    /game/          # GameManager
    /projectiles/   # ProjectileBase
/memory-bank        # Project documentation
```

## ⚙️ Configuration

Key settings in `project.godot`:
- **Resolution**: 1080x1920 (mobile portrait)
- **Stretch Mode**: canvas_items
- **Target FPS**: 60

## 📊 Game Balance

| Parameter | Value |
|-----------|-------|
| Starting Gold | 500 |
| Starting Lives | 20 |
| Base Enemies/Wave | 8 (+2 per wave) |
| Boss Waves | Every 10 waves |
| HP Scaling | `base × 1.15^wave` |
| Upgrade Cost | `base × level^1.5` |

## 🗺️ Roadmap

- [ ] Additional levels
- [ ] Main menu & pause screen
- [ ] Sound effects & music
- [ ] Visual polish (particles, animations)
- [ ] Mobile touch optimization
- [ ] New elements (Light, Shadow)
- [ ] Endless mode leaderboard

## 📝 License

MIT License - feel free to use and modify!

---

Built with ❤️ using Godot Engine
