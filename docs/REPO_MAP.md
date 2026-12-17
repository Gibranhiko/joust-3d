# Mapa de Eggbound

Generado con `npm run map`. Imports y reexportaciones locales estáticas. Las consultas leen el código actual.

`npm run context -- combat|flight|targeting|camera|egg|powers|world|adventure|persistence|backup|bots|balance|hud|menus|audio|loop | impact <symbol>`

## Arena y clásico

- Arena `arena` → wardrobe, secrets, core/targeting, followCamera, titleScene, menus, powerArt, sound, sparks, motion, valley, poof, escape, profile, core/adventure, progressMenu, core/combat, core/balance, core/random
- Arena `core/adventure`
- Arena `core/backup` → core/progress
- Arena `core/balance`
- Arena `core/combat` → core/balance
- Arena `core/progress`
- Arena `core/random`
- Arena `core/targeting` → core/balance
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
- Arena `progressMenu` → core/adventure, core/progress, profile
- Otro `scenes/GameScene` → types, platformLayout, entities/Player, entities/Enemy, entities/Egg, entities/Pterodactyl, systems/InputSystem, systems/PhysicsSystem, systems/AISystem, systems/CollisionSystem, systems/WaveSystem, systems/AudioSystem, ui/ParticleSystem, ui/FloatingText, ui/Minimap, shaders/LavaMaterial
- Otro `scenes/MenuScene` → managers/SaveManager
- Arena `secrets` → valley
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
- Arena `wardrobe`

## Funciones de arena.ts

- resize L41-46
- piece L57-66
- cone L67-69
- island L73-94
- mesh L175-179
- warningRing L181-198
- rider L199-279
- active L301-303
- equip L304-311
- pickup L312-328
- floor L356-361
- drop L362-402
- burst L403-409
- dispose L410-414
- recenter L442-444
- cameraInput L445-458
- stick L459-465
- poll L466-499
- flash L501-506
- deny L507-515
- ready L516-520
- tip L521-524
- spawn L525-558
- reset L560-613
- kill L614-671
- seconds L672-674
- power L675-711
- walls L714-749
- blocked L750-757
- shock L758-769
- move L770-1046
- duel L1048-1091
- hatch L1095-1121
- steer L1122-1179
- step L1180-1339
- leaderName L1340-1342
- checkpoint L1343-1360
- trackAdventure L1361-1411
- ranking L1413-1430
- gesture L1468-1470
- positionCamera L1471-1505
- draw L1506-1707
- menu L1730-1745
- results L1746-1784
- pause L1785-1805
- start L1806-1818
- frame L1862-1907
