# Mapa de Eggbound

Generado con `npm run map`. Imports y reexportaciones locales estáticas. Las consultas leen el código actual.

`npm run context -- combat|flight|egg|powers|world|persistence|bots|hud|audio|loop | impact <symbol>`

## Arena y clásico

- Arena `arena` → powerArt, sound, sparks, motion, valley, poof, escape, profile
- Otro `entities/Egg` → types, entities/Rider
- Otro `entities/Enemy` → entities/Rider, types
- Otro `entities/Player` → entities/Rider
- Otro `entities/Pterodactyl`
- Otro `entities/Rider` → types
- Arena `escape` → poof
- Otro `GameEngine` → scenes/GameScene, scenes/MenuScene, systems/InputSystem, systems/AudioSystem, systems/PhysicsSystem, managers/AssetManager, managers/SaveManager, ui/HUD, ui/Minimap, ui/PlatformEditor, platformLayout
- Otro `main` → GameEngine
- Otro `managers/AssetManager`
- Otro `managers/SaveManager`
- Arena `motion`
- Otro `platformLayout` → types
- Arena `poof`
- Arena `powerArt`
- Arena `profile`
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

- displayProfile L17-22
- resize L30-35
- rand L44-47
- piece L49-58
- cone L59-61
- island L65-86
- mesh L166-170
- warningRing L172-189
- rider L190-270
- active L293-295
- equip L296-303
- pickup L304-320
- floor L348-353
- drop L354-394
- burst L395-401
- dispose L402-406
- stick L419-425
- poll L426-463
- drain L464-467
- flash L469-474
- deny L475-483
- ready L484-488
- tip L489-492
- spawn L493-529
- reset L531-577
- kill L578-635
- seconds L636-638
- power L639-675
- walls L678-713
- blocked L714-721
- shock L722-733
- move L734-977
- duel L980-1020
- hatch L1024-1051
- steer L1052-1115
- step L1116-1275
- ranking L1278-1295
- draw L1317-1548
- menu L1551-1559
- restart L1560-1563
- results L1568-1605
- pause L1606-1625
- start L1626-1632
- frame L1668-1707
