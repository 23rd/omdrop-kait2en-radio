pkgname=omdrop-kait2en-radio
pkgver=0.1.0
pkgrel=1
# The clean-install prototype used 0.1.0.rcd0cfc7.
epoch=1
pkgdesc='KaiT2en AWDL radio backend for Omdrop on T2 Macs'
arch=('x86_64')
url='https://github.com/23rd/omdrop-kait2en-radio'
license=('GPL-3.0-or-later')
depends=('omdrop-core' 'iproute2' 'systemd' 'glibc' 'gcc-libs')
# GCC LTO objects from ring cannot be linked by Rust's LLVM linker.
options=('!lto')

makedepends=('cargo')
checkdepends=('python')
conflicts=('omdrop-awdl' 'brcmfmac-awdl-dkms' 'omdrop-owl' 'omdrop-bcm4360')

_hooks=640824b5c3848f090b52625771d3cd569bf8729a
source=("t2drop-$pkgver.tar.gz::https://github.com/23rd/KaiT2en-Fedora/releases/download/t2drop-awdl-only-v$pkgver/t2drop-$pkgver.tar.gz"
        "$pkgname-$_hooks.tar.gz::https://codeload.github.com/23rd/omdrop-kait2en-radio/tar.gz/$_hooks")
sha256sums=('cd6f9d25c95ee88688069cb7b29639620e4ffd69e313449c74a171ff7c209c88'
            'd794cb0ab5ad2cdbfc91b82ec1acbf8707ad171b18fec58efcd231feac3635bb')

prepare() {
    cd "t2drop-$pkgver"
    cargo fetch --locked
}

build() {
    cd "t2drop-$pkgver"
    cargo build --release --frozen
}

check() {
    (cd "t2drop-$pkgver" && cargo test --release --frozen)
    (cd "$pkgname-$_hooks" && sh tests/hooks.sh)
}

package() {
    install -Dm755 "t2drop-$pkgver/target/release/t2drop" "$pkgdir/usr/lib/omdrop-kait2en/t2drop"
    cd "$pkgname-$_hooks"
    install -Dm755 -t "$pkgdir/usr/lib/omdrop/radio" radio/*
    install -Dm644 -t "$pkgdir/usr/lib/systemd/system" omdrop-kait2en-radio.service
}
