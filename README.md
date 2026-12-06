# KaiT2en radio backend for Omdrop

The contract v1 hooks in `radio/` install in `/usr/lib/omdrop/radio/`. They share this directory with other backend packages. Install one backend at a time. Install `omdrop-kait2en-radio.service` in `/usr/lib/systemd/system/`. The unit expects an AWDL-capable brcmfmac kernel and `/usr/lib/omdrop-kait2en/t2drop` with the `awdl-only` command. The Arch PKGBUILD builds the pinned t2drop source release and the tested hooks. With omdrop-core installed, run `makepkg -si` as a regular user in this repository. The package requires a kernel with KaiT2en AWDL support.

The original hooks were tested on a MacBookPro15,1 with BCM4364 (14e4:4464), Omarchy 4.5.0, linux-t2 1:7.2.15.arch1-2, t2drop cd0cfc7, Omdrop 0.20.0-1 and omdrop-core 0.1.18. A Mac14,6 sent a 1.46 MB video and received a 53 B file. A MacBookPro9,2 sent 53 B via opendrop. See the [clean-install report](https://github.com/netmojo-systems/omdrop-plugin/pull/162) for pins and transfer results.

Use a lowercase single-label system hostname with the default Omdrop AWDL host. The service advertises %H-awdl, port 8771 and flags 137. Core overrides can produce a different advertisement. The probe currently recognizes the tested PCI ID. The backend sets `announce.plain: true` so KaiT2en can encapsulate core's Ethernet II frames. A MacBookPro9,2 running High Sierra captured 118 uniquely marked plain announcements on awdl0 with Apple SNAP, an 802.1Q tag and AWDL sequence numbers 6156–6355. The same capture contained 127 announcements sent with core's own SNAP header: these retained core's sequence numbers 0–79 and lacked the tag. Each mode sent two bursts of 80 frames. This confirms backend encapsulation on the tested BCM4364 setup. Both formats reached the peer capture point.

With plain=false, OpenDrop on MacBookPro9,2 sent a 1 MiB file to the T2 receiver over awdl0. The test supplied the advertised DNS name for TLS and connected directly to the link-local address. Upload returned HTTP 200 and SHA-256 matched. In the other direction, the OpenDrop test receiver accepted Discover and Ask with a temporary X.509 v3 certificate, then rejected Omdrop's application/x-dvzip upload.

With core 0.1.18, stopping the radio service during an unbounded window made tick return 4 and core report visible=false with reason no_awdl0.

Run `sh tests/hooks.sh` and `shellcheck radio/* tests/hooks.sh` to check the hooks.
