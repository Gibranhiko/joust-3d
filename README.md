# Eggbound

Juego de vuelo, pisotones y robo de poderes. El desarrollo activo está en [Roblox](games/roblox). La [versión web](games/web) se conserva como referencia jugable.

## Probar en Studio

Desde la raíz, con [Rojo 7.8](https://rojo.space/docs/v7/getting-started/installation/) instalado, ejecuta:

```powershell
Set-Location games/roblox
rojo build -o Eggbound.rbxlx
```

Abre el archivo local en Studio y pulsa **Play (F5)**. La isla y los jinetes aparecen al jugar. En modo edición el mapa se ve vacío. Para dos jugadores usa **Server & Clients** con dos clientes. Evita el modo Run, que simula sin jugador.

| Acción | Teclado y ratón | Mando |
|---|---|---|
| Moverte | WASD | Stick izquierdo |
| Mirar | Arrastrar con botón derecho o Q/E | Stick derecho |
| Centrar | C | R3 |
| Aletear | Espacio | A o RT |
| Correr | Shift desde tierra | RB |
| Picada | Shift en el aire | B o LT |
| Poder | F | X |
| Brincar como huevo | Dirección + toques de Espacio | Stick + toques de A |

Sube por encima de otro jinete y cae sobre él. El huevo sale disparado, está protegido 1.5 segundos y vuelve a ser jinete si escapa. Atrápalo para equipar Tornado, Meteorito o Dash. El marcador dura la sesión.

Se probó el juego en Studio con un jugador y con dos clientes locales. En Studio pulsa **P** para mostrar u ocultar los FPS y el tiempo medio por fotograma. Falta validar con mando físico. El archivo de Studio se genera localmente a partir del código del repo.

[Backlog](docs/BACKLOG.md) · [Diseño técnico y pruebas](docs/roblox/MVP.md) · [Decisiones](docs/DECISIONS.md)
