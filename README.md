# placa-led

Efectos para el LED integrado de la **MSI B350 GAMING PLUS** (MS-7A34) en Linux,
con una ventana sencilla (GTK4 + libadwaita) y una orden de terminal. Funciona
sin root y convive con [OpenRGB](https://openrgb.org).

![Ventana «LED de la placa»](docs/captura.png)

## Qué hace

El LED integrado de esta placa es **de un solo color (rojo)**: se le puede
cambiar el efecto, no el color. El propio software de MSI lo trata así: en la
tabla de GAMING APP la placa tiene una sola zona, `MB Gaming LED`, y es del
tipo sin color. Los colores RGB solo salen por el conector de tiras de 12 V
(JRGB).

| Modo | Efecto |
|---|---|
| `temperatura` | fijo en reposo, respira desde 60 °C y parpadea desde 75 °C (por omisión) |
| `fijo` | siempre encendido |
| `respirar` | respiración (la hace el chip) |
| `parpadeo`, `parpadeo-medio`, `parpadeo-lento` | parpadeo del chip a tres velocidades |
| `destello` | un destello por segundo, como el *Flashing* de GAMING APP |
| `doble` | doble destello, como el *DoubleFlashing* de GAMING APP |
| `aleatorio` | cambia de efecto al azar cada 10 s, como el *Random* de GAMING APP |
| `apagado` | LED apagado |

## Instalar (Arch Linux)

```sh
git clone https://github.com/1985a/placa-led.git
cd placa-led
makepkg -si
sudo systemctl enable --now placa-efectos.service
```

En otras distribuciones: `sudo make install`, y después
`sudo systemd-tmpfiles --create` y el mismo `systemctl enable`.

## Uso

- **Ventana:** «LED de la placa» en el menú de aplicaciones, o `placa-led-gui`.
- **Terminal:**
  ```sh
  placa-led            # modo actual y lista de modos
  placa-led respirar   # cambiar de modo
  ```

Cualquier usuario del grupo `users` puede cambiar el modo. El cambio se aplica
en menos de medio segundo.

## Cómo funciona

- `placa-led` y la ventana **no tocan el hardware**: solo escriben el modo en
  `/etc/placa-rgb/modo`.
- `placa-efectos` es un servicio de systemd que lee ese archivo y programa el
  Super I/O **Nuvoton NCT6795D** por `/dev/port`. Toca el registro `0xE4` del
  dispositivo lógico `0x12`, en formato `p bbb`: `p` es la respiración y `bbb`
  el parpadeo (`000` fijo, `001` apagado, `010`–`111` de rápido a lento).
- El servicio corre con una sola capacidad (`CAP_SYS_RAWIO`), sin red y con
  acceso solo a `/dev/port`. Antes de tocar nada comprueba que la placa sea MSI
  y que el chip sea un NCT6795D.
- Destello y doble destello se hacen encendiendo y apagando el LED por
  programa: 100 ms encendido y 100 o 200 ms apagado, igual que
  `SetFlashingMode` y `SetDualBlinkingMode` en la `MBAPI_x86.dll` de GAMING APP.

### Convivencia con OpenRGB

El controlador MSI-RGB de OpenRGB pone el chip en modo de configuración **una
sola vez**, al detectar los dispositivos, y nunca sale. Si otro programa saca
al chip de ese modo (escribiendo `0xAA` en el puerto `0x4E`), OpenRGB deja de
poder escribir sin avisar. Por eso `placa-efectos`:

- vuelve a entrar al modo de configuración en cada acceso y **nunca** sale de él;
- si OpenRGB está activo, espera a que termine su detección antes de empezar;
- se reinicia junto con `openrgb.service` (`PartOf=`), porque la detección
  borra el efecto.

## Otras placas

Pensado y probado en la B350 GAMING PLUS (revisión 4.0). Otras placas MSI de
la misma época con NCT6795D y LED controlado por el registro `0xE4` deberían
funcionar. Úsalo en ellas bajo tu responsabilidad: el programa escribe
directamente en registros del chip de la placa.

## Licencia

GPL-3.0-or-later.
