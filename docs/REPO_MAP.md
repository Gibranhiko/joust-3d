# Mapa de Eggbound

Generado con `npm run map`. Imports y reexportaciones locales estáticas. Las consultas leen el código actual.

`npm run context -- combat|flight|egg|powers|world|persistence|bots|balance|hud|audio|loop | impact <symbol>`

## Arena y clásico

- Arena `arena` → powerArt, sound, sparks, motion, valley, poof, escape, profile, core/progress, core/combat, core/balance, core/random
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
- Arena `profile` → core/progress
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

- displayProfile L30-35
- resize L43-48
- piece L59-68
- cone L69-71
- island L75-96
- mesh L176-180
- warningRing L182-199
- rider L200-280
- active L302-304
- equip L305-312
- pickup L313-329
- floor L357-362
- drop L363-403
- burst L404-410
- dispose L411-415
- stick L428-434
- poll L435-472
- flash L474-479
- deny L480-488
- ready L489-493
- tip L494-497
- spawn L498-534
- reset L536-582
- kill L583-639
- seconds L640-642
- power L643-679
- walls L682-717
- blocked L718-725
- shock L726-737
- move L738-991
- duel L993-1036
- hatch L1040-1067
- steer L1068-1131
- step L1132-1291
- ranking L1294-1311
- draw L1333-1564
- menu L1568-1576
- restart L1577-1580
- results L1585-1622
- pause L1623-1642
- start L1643-1649
- frame L1685-1724
