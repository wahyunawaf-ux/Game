# V51 LAN Test Report

## What was tested and how
Two headless game processes on this machine (loopback), current build:
host process started with `--mp-host`, client with `--mp-join` after 4 s.
This validates the ENet session, lobby signal flow, and snapshot exchange
mechanism only — it is **not** a two-physical-device test.

## Results (loopback, this build)
```
HOST: MP_HOST_OK id=1
      MP_PEER_CONNECTED id=1155230408
      MP_SNAPSHOT_RX from=1155230408
JOIN: MP_CLIENT_OK id=1155230408
      MP_SNAPSHOT_RX from=1
```
Both directions exchange snapshots (position/facing/anim/HP/down state)
after connection. Lobby ready/character, chest sequence anti-duplication,
revive progress, vote-sleep, kick/ban, and reconnect logic are covered by
behavior checks in `tests/smoke_test.gd` (201 checks include in-process
host lifecycle, weather sync application, chest sequence replay block).

## NOT VERIFIED on physical devices
- Two separate phones/tablets on one LAN (discovery is by IP entry only;
  in-game join uses 127.0.0.1 loopback — a LAN host IP must be entered by
  editing/using the lobby address display, no LAN browser exists).
- NAT/firewall/router isolation, host-exit handling on real networks,
  latency/jitter behavior, revive-by-partner across two devices.
- Join via lobby UI on a second screen (client lobby screenshot in this
  pass uses the loopback join path from the main menu).

Status: mechanism PASS on loopback; two-device LAN = NOT VERIFIED.
