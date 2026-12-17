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

- resize L29-34
- rand L43-46
- piece L48-57
- cone L58-60
- island L64-85
- mesh L165-169
- warningRing L171-188
- rider L189-269
- active L292-294
- equip L295-302
- pickup L303-319
- floor L347-352
- drop L353-393
- burst L394-400
- dispose L401-405
- stick L418-424
- poll L425-462
- drain L463-466
- flash L468-473
- deny L474-482
- ready L483-487
- tip L488-491
- spawn L492-528
- reset L529-574
- kill L575-632
- seconds L633-635
- power L636-672
- walls L675-710
- blocked L711-718
- shock L719-730
- move L731-974
- duel L977-1017
- hatch L1021-1048
- steer L1049-1112
- step L1113-1272
- ranking L1275-1292
- draw L1314-1545
- menu L1548-1556
- restart L1557-1560
- results L1565-1592
- pause L1593-1612
- start L1613-1619
- frame L1655-1694
