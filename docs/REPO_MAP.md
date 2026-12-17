# Mapa de Eggbound

Generado con `npm run map`. Imports y reexportaciones locales estáticas. Las consultas leen el código actual.

`npm run context -- combat|flight|egg|powers|world|persistence|backup|bots|balance|hud|menus|audio|loop | impact <symbol>`

## Arena y clásico

- Arena `arena` → titleScene, menus, powerArt, sound, sparks, motion, valley, poof, escape, profile, progressMenu, core/combat, core/balance, core/random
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

- resize L37-42
- piece L53-62
- cone L63-65
- island L69-90
- mesh L170-174
- warningRing L176-193
- rider L194-274
- active L296-298
- equip L299-306
- pickup L307-323
- floor L351-356
- drop L357-397
- burst L398-404
- dispose L405-409
- stick L424-430
- poll L431-466
- flash L468-473
- deny L474-482
- ready L483-487
- tip L488-491
- spawn L492-528
- reset L530-576
- kill L577-633
- seconds L634-636
- power L637-673
- walls L676-711
- blocked L712-719
- shock L720-731
- move L732-985
- duel L987-1030
- hatch L1034-1061
- steer L1062-1125
- step L1126-1285
- ranking L1288-1305
- draw L1328-1565
- menu L1575-1590
- results L1591-1618
- pause L1619-1634
- start L1635-1645
- frame L1685-1724
