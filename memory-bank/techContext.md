# Technical Context

## Engine & Version
- Godot 4.x (4.3+)
- GDScript (recommended)

## Project Structure
```
/scenes
    /towers/t1/     - Tier 1 tower scenes
    /towers/t2/     - Tier 2 tower scenes  
    /towers/t3/     - Tier 3 tower scenes
    /enemies/       - Enemy scenes
    /projectiles/   - Projectile scenes
    /ui/            - UI scenes
    /levels/        - Level scenes
    /main/          - Main game scene
/scripts
    /towers/        - Tower scripts (TowerBase + tier-specific)
    /enemies/       - Enemy scripts (EnemyBase + type-specific)
    /managers/      - Autoloaded managers
    /ui/            - UI scripts
    /game/          - Game management
    /projectiles/   - Projectile scripts
```

## Autoloaded Singletons
- `ResourceManager` - Gold and essence management
- `FusionManager` - Tower fusion logic
- `WaveManager` - Wave spawning and progression

## Key Technical Decisions
1. **Path-based movement**: Enemies follow Path2D curves
2. **Area2D detection**: Towers use Area2D for range detection
3. **Signal-based communication**: Loose coupling between systems
4. **Scene inheritance**: Tower and enemy types extend base classes

## Performance Considerations
- Target: 60 FPS
- Object pooling for projectiles
- Efficient enemy cleanup
- Polygon2D for simple visuals (no external assets needed)

## Collision Layers
- Layer 1: Default
- Layer 2: Enemies
- Layer 4: Tower click areas

