#!/bin/sh
set -eu

# Run with a private sysfs fixture and stubbed Linux commands.
cd "$(dirname "$0")/.."
fixture=$(mktemp -d)
trap 'rm -rf "$fixture"' EXIT
mkdir -p "$fixture/sys/class/net/awdl0" "$fixture/bin"
for hook in radio/*; do
    sed "s|/sys/|$fixture/sys/|g" "$hook" > "$fixture/bin/${hook##*/}"
done
cat > "$fixture/bin/systemctl" <<'STUB'
#!/bin/sh
exit "${UNIT_STATUS:-0}"
STUB
cat > "$fixture/bin/ip" <<'STUB'
#!/bin/sh
echo 'fe80::1 dev awdl0 lladdr 02:00:00:00:00:01 PERMANENT'
STUB
chmod +x "$fixture"/bin/*
export PATH="$fixture/bin:$PATH"
expect() {
    want=$1
    shift
    got=0
    "$@" || got=$?
    [ "$want" = "$got" ] || { echo "$*: expected $want, got $got" >&2; exit 1; }
}
expect 2 tick
expect 2 tick invalid
expect 2 probe
expect 2 peers extra
expect 2 down invalid
expect 2 up extra
expect 0 tick 1
UNIT_STATUS=3 expect 4 tick 2
[ "$(peers)" = '02:00:00:00:00:01 rssi=?' ]
rmdir "$fixture/sys/class/net/awdl0"
expect 4 tick 3
[ -z "$(peers)" ]
probe --json | python3 -c 'import json,sys; p=json.load(sys.stdin); assert p["hooks"] == 1 and p["hardware"] is False and "contract" not in p'
