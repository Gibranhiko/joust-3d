# Mapa de Eggbound

Generado con `npm run map`. Imports y reexportaciones locales estáticas. Las consultas leen el código actual.

`npm run context -- combat|flight|egg|powers|world|persistence|backup|bots|balance|hud|audio|loop | impact <symbol>`

## Arena y clásico

- Arena `arena` → powerArt, sound, sparks, motion, valley, poof, escape, profile, progressMenu, core/combat, core/balance, core/random
- Arena `core/backup` → core/progress
- Arena `core/balance`
- Arena `core/combat` → core/balance
- Arena `core/progress`
- Arena `core/random`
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
- Arena `motion`
- Otro `platformLayout` → types
- Arena `poof`
- Arena `powerArt`
- Arena `profile` → core/progress, core/backup
- Arena `progressMenu` → core/backup, core/progress, profile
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
- Otro `types`
- Otro `ui/FloatingText`
- Otro `ui/HUD` → types
- Otro `ui/Minimap` → entities/Player, entities/Enemy, entities/Egg, entities/Pterodactyl
- Otro `ui/ParticleSystem`
- Otro `ui/PlatformEditor` → platformLayout, types
- Arena `valley`

## Funciones de arena.ts

- resize L35-40
- piece L51-60
- cone L61-63
- island L67-88
- mesh L168-172
- warningRing L174-191
- rider L192-272
- active L294-296
- equip L297-304
- pickup L305-321
- floor L349-354
- drop L355-395
- burst L396-402
- dispose L403-407
- stick L420-426
- poll L427-464
- flash L466-471
- deny L472-480
- ready L481-485
- tip L486-489
- spawn L490-526
- reset L528-574
- kill L575-631
- seconds L632-634
- power L635-671
- walls L674-709
- blocked L710-717
- shock L718-729
- move L730-983
- duel L985-1028
- hatch L1032-1059
- steer L1060-1123
- step L1124-1283
- ranking L1286-1303
- draw L1325-1556
- menu L1560-1568
- restart L1569-1572
- results L1577-1605
- pause L1606-1625
- start L1626-1633
- frame L1669-1708
