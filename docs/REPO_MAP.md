# Mapa de Eggbound

Generado con `npm run map`. Imports y reexportaciones locales estáticas. Las consultas leen el código actual.

`npm run context -- combat|flight|camera|egg|powers|world|persistence|backup|bots|balance|hud|menus|audio|loop | impact <symbol>`

## Arena y clásico

- Arena `arena` → followCamera, titleScene, menus, powerArt, sound, sparks, motion, valley, poof, escape, profile, progressMenu, core/combat, core/balance, core/random
- Arena `core/backup` → core/progress
- Arena `core/balance`
- Arena `core/combat` → core/balance
- Arena `core/progress`
- Arena `core/random`
- Otro `devBackups` → core/backup, profile
- Otro `entities/Egg` → types, entities/Rider
- Otro `entities/Enemy` → entities/Rider, types
- Otro `entities/Player` → entities/Rider
- Otro `entities/Pterodactyl`
- Otro `entities/Rider` → types
- Arena `escape` → core/balance, poof
- Arena `followCamera`
- Otro `GameEngine` → scenes/GameScene, scenes/MenuScene, systems/InputSystem, systems/AudioSystem, systems/PhysicsSystem, managers/AssetManager, managers/SaveManager, ui/HUD, ui/Minimap, ui/PlatformEditor, platformLayout
- Otro `main` → GameEngine
- Otro `managers/AssetManager`
- Otro `managers/SaveManager`
- Arena `menus` → sound, core/balance
- Arena `motion`
- Otro `platformLayout` → types
- Arena `poof`
- Arena `powerArt`
- Arena `profile` → core/progress, core/backup
- Arena `progressMenu` → core/progress, profile
- Otro `scenes/GameScene` → types, platformLayout, entities/Player, entities/Enemy, entities/Egg, entities/Pterodactyl, systems/InputSystem, systems/PhysicsSystem, systems/AISystem, systems/CollisionSystem, systems/WaveSystem, systems/AudioSystem, ui/ParticleSystem, ui/FloatingText, ui/Minimap, shaders/LavaMaterial
- Otro `scenes/MenuScene` → managers/SaveManager
- Otro `shaders/LavaMaterial`
- Arena `sound`
- Arena `sparks`
- Otro `systems/AISystem` → types, entities/Enemy, systems/PhysicsSystem
- Otro `systems/AudioSystem`
- Otro `systems/CollisionSystem` → types, entities/Rider, entities/Egg
- Otro `systems/InputSystem`
- Otro `systems/PhysicsSystem` → types, platformLayout, entities/Rider, entities/Egg
- Otro `systems/WaveSystem` → types
- Arena `titleScene` → motion
- Otro `types`
- Otro `ui/FloatingText`
- Otro `ui/HUD` → types
- Otro `ui/Minimap` → entities/Player, entities/Enemy, entities/Egg, entities/Pterodactyl
- Otro `ui/ParticleSystem`
- Otro `ui/PlatformEditor` → platformLayout, types
- Arena `valley`

## Funciones de arena.ts

- resize L38-43
- piece L54-63
- cone L64-66
- island L70-91
- mesh L171-175
- warningRing L177-194
- rider L195-275
- active L297-299
- equip L300-307
- pickup L308-324
- floor L352-357
- drop L358-398
- burst L399-405
- dispose L406-410
- recenter L424-426
- cameraInput L427-440
- stick L441-447
- poll L448-479
- flash L481-486
- deny L487-495
- ready L496-500
- tip L501-504
- spawn L505-538
- reset L540-586
- kill L587-641
- seconds L642-644
- power L645-681
- walls L684-719
- blocked L720-727
- shock L728-739
- move L740-982
- duel L984-1027
- hatch L1031-1057
- steer L1058-1115
- step L1116-1275
- ranking L1278-1295
- positionCamera L1318-1351
- draw L1352-1565
- menu L1575-1590
- results L1591-1618
- pause L1619-1634
- start L1635-1645
- frame L1684-1725
