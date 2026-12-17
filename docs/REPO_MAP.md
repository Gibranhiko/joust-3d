# Mapa de Eggbound

Generado con `npm run map`. Imports y reexportaciones locales estáticas. Las consultas leen el código actual.

`npm run context -- combat|flight|egg|powers|world|persistence|bots|hud|audio|loop | impact <symbol>`

## Arena y clásico

- Arena `arena` → powerArt, sound, sparks, motion, valley, poof, escape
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

- resize L21-26
- rand L35-38
- piece L40-49
- cone L50-52
- island L56-77
- mesh L157-161
- warningRing L163-180
- rider L181-261
- active L284-286
- equip L287-294
- pickup L295-311
- floor L339-344
- drop L345-385
- burst L386-392
- dispose L393-397
- stick L410-416
- poll L417-454
- drain L455-458
- flash L460-465
- deny L466-474
- ready L475-479
- tip L480-483
- spawn L484-520
- reset L521-566
- kill L567-624
- seconds L625-627
- power L628-664
- walls L667-702
- blocked L703-710
- shock L711-722
- move L723-966
- duel L969-1009
- hatch L1013-1040
- steer L1041-1104
- step L1105-1264
- ranking L1267-1284
- draw L1306-1537
- menu L1540-1548
- restart L1549-1552
- results L1557-1584
- pause L1585-1604
- start L1605-1611
- frame L1647-1686
