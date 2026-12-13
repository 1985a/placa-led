# Paquete local: clona el repositorio y ejecuta `makepkg -si` dentro de la carpeta.
pkgname=placa-led
pkgver=1.0.0
pkgrel=1
pkgdesc="Efectos del LED integrado de placas MSI con Super I/O Nuvoton NCT6795D (B350 Gaming Plus), con interfaz GTK4"
arch=('any')
url="https://github.com/1985a/placa-led"
license=('GPL-3.0-or-later')
depends=('python' 'python-gobject' 'gtk4' 'libadwaita' 'systemd')
optdepends=('openrgb: convive con su servidor; placa-efectos espera a que termine la detección')
makedepends=('make')
install=placa-led.install
backup=()

build() {
  cd "$startdir"
  make check
}

package() {
  cd "$startdir"
  make DESTDIR="$pkgdir" PREFIX=/usr install
}
