# Frostbound 3D v5.3 — LAN / Multiplayer Report

## Root cause found

The v5.2 APK declared no permissions:

```
$ aapt2 dump permissions exports/Frostbound3D-v87-debug-signed.apk
package: org.frostbound3d.game
```

`export_presets.cfg` had `permissions/custom_permissions=PackedStringArray()` on
both presets. Godot does not add `INTERNET` for you, so any ENet socket on Android
fails at `create_server()`/`create_client()`, which is what the recording showed
as "Could not host (port 4242 busy?)."

v5.3 sets, on both presets:

```
permissions/custom_permissions=PackedStringArray("android.permission.INTERNET", "android.permission.ACCESS_NETWORK_STATE")
```

Verified in the built APK:

```
$ aapt2 dump permissions exports/Frostbound3D-v88-debug-signed.apk
package: org.frostbound3d.game
uses-permission: name='android.permission.INTERNET'
uses-permission: name='android.permission.ACCESS_NETWORK_STATE'
```

## Code changes

- `_mp_host(port := 4242) -> bool`: closes an existing peer first, localizes the
  failure (`mp_host_fail` with the ENet error code), stores the address in
  `mp_host_addr`, returns whether hosting started.
- `_mp_join(address) -> bool`: trims and validates the address, closes an
  existing peer, localizes failures, returns whether the client started.
- `_mp_stop(silent := false)`: used when switching between host/join so a second
  press does not leak a peer.
- `_mp_local_address()`: prefers 192.168/10/172 ranges, skips loopback and
  link-local, falls back to `127.0.0.1`.
- Main menu `Host LAN` only opens the lobby when hosting actually started, so a
  failure no longer drops you into the world with no session.
- Lobby: shows `Alamat perangkat ini: <lan ip>` for the host, an IP `LineEdit`
  (`Masukkan IP host, mis. 192.168.1.10`) plus `Buat Game (Host)` and
  `Gabung ke IP` for offline, and the previous `Join 127.0.0.1 (same device
  test)` button is gone.

## Loopback verification (two processes, one VM)

`tests/_probe_lan.gd` instantiates the real scene, then either hosts or joins.

```
host:   MP_HOST_OK id=1 addr=172.18.0.1
        MP_TEST host_ok=true addr=172.18.0.1 mode=host
        MP_PEER_CONNECTED id=1270069121
        MP_TEST host_saw_peer=[1270069121]
client: MP_TEST join_ok=true ip=127.0.0.1
        MP_CLIENT_OK id=1270069121
        MP_TEST client_connected=true id=1270069121
```

This proves: socket creation, host/join handshake, peer registration, and the
roster signal path.

## Not verified

- Two physical Android phones on the same Wi-Fi (ARP/firewall/AP isolation on the
  router is the usual blocker, and it cannot be tested from this VM).
- Hosting from the phone's UI and joining by the address shown in its lobby.
- Reconnect behaviour after the host backgrounds the app.
