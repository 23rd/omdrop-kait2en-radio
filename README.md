# KaiT2en radio backend for Omdrop

The contract v1 hooks in `radio/` install in `/usr/lib/omdrop/radio/`. They share this directory with other backend packages. Install one backend at a time. Install `omdrop-kait2en-radio.service` in `/usr/lib/systemd/system/`. The unit expects an AWDL-capable brcmfmac kernel and `/usr/lib/omdrop-kait2en/t2drop` with the `awdl-only` command. Packaging awaits a t2drop release.

The original hooks were tested on a MacBookPro15,1 with BCM4364 (14e4:4464), Omarchy 4.5.0, linux-t2 1:7.2.15.arch1-2, t2drop cd0cfc7, Omdrop 0.20.0-1 and omdrop-core 0.1.18. A Mac14,6 sent a 1.46 MB video and received a 53 B file. A MacBookPro9,2 sent 53 B via opendrop. See the [clean-install report](https://github.com/netmojo-systems/omdrop-plugin/pull/162) for pins and transfer results.

Use a lowercase single-label system hostname with the default Omdrop AWDL host. The service advertises %H-awdl, port 8771 and flags 137. Core overrides can produce a different advertisement. The probe currently recognizes the tested PCI ID. The original setup used plain Ethernet announcements. On the external Omarchy installation, macOS discovered a fresh AirDrop instance over AWDL with both plain=true and plain=false. The firmware also advertises the service, so this observation alone does not identify which encapsulation delivers core's announcements. With plain=false, OpenDrop on MacBookPro9,2 sent a 1 MiB file to the T2 receiver over awdl0. The test supplied the advertised DNS name for TLS and connected directly to the link-local address. Upload returned HTTP 200 and SHA-256 matched. In the other direction, the OpenDrop test receiver accepted Discover and Ask with a temporary X.509 v3 certificate, then rejected Omdrop's application/x-dvzip upload.

With core 0.1.18, stopping the radio service during an unbounded window made tick return 4 and core report visible=false with reason no_awdl0.

Run `sh tests/hooks.sh` and `shellcheck radio/* tests/hooks.sh` to check the hooks.
