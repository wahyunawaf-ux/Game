# Frostbound 3D v5.4 — LAN Multiplayer Report (Wave 3)

**Date:** 2026-12-12
**Status:** **Loopback automated PASS; two-physical-device LAN test: NOT VERIFIED.** This VM cannot provide two different devices on real Wi-Fi; loopback (127.0.0.1) only proves protocol correctness on one machine, not physical LAN, NAT/router, Android hotspot, Wi-Fi latency, or two-phone rendering.

## Real LAN architecture (unchanged, verified in code + loopback)
- **ENet peer-to-peer relay-free host/join**, port 4242, `create_server(port, 8)` / `create_client(ip, 4242)`; discovery is manual IP + local address helper `_mp_local_address()`; no internet relay; no account; no cloud. Host-authoritative arbitration for shared chest ops, revive, weather/time, kicks, sleep, roster; client-server snapshot relay for player pose `_rpc_snapshot` (pos/facing/anim/hp/downed at ~0.15 s); lobby `_rpc_lobby`, roster `_rpc_roster`, ping `_rpc_ping_place`, sleep vote, revive `_rpc_revived`, reconnect auto-retry, `_rpc_chest_op` + `_rpc_chest_state`, disconnect/reconnect handling, host-exit handling, `_mp_stop`, kick. Firewall requires UDP+TCP open on 4242 on LAN; physical devices must share the same Wi-Fi subnet; Android INTERNET permission included; router AP isolation would block it (user-side check).
- **Not claimed:** NAT hole punching, internet play, encryption, matchmaking, voice, full persistent server, seamless late-join world sync, per-player inventory synchronization (not present in v5.3; shared **chest** is synced). No claims beyond what code implements.

## Changes in v5.4 (Wave 3)
- `_rpc_chest_state` RPC changed `unreliable → reliable` so shared-chest snapshots aren't silently dropped (safe improvement; smoke regression re-run).
- `tests/_probe_lan.gd` rewritten as phase-synced two-process probe; phase barriers (`syncpoint`, sentinel files); coverage:
  - **Position & rotation & animation** sync (client moves + injected key; host `remote_pos`, `remote_facing`, `remote_anim_state==Walk`, match `client_anim`; also `remote_hp`, `remote_down`).
  - **Inventory + chest** shared state: host deposits `wood/stone/scrap/cloth`, `_chest_deposit_all`, verifies shared `chest_storage`, `_chest_withdraw_all`; host inventory `_item_count`/`inventory` restored; **client receives `_rpc_chest_state` snapshots** (deposited `wood=5`, `scrap=7`, then empty); per-player inventory remains private; chest sync after deposit + withdraw; **client-personal-inventory contributions to the shared chest are not implemented in baseline** (client `_chest_deposit_all` asks host; host moves host inventory); documented rather than fabricated.
  - **Revive**: client `mp_down=true health=0`; host `remote_down` observed; host proximity + `mp_down=false`; `_rpc_revived`; client `mp_down=false`, `health=45`, `revived`; host `remote_down` cleared; `mp_revive_progress` reset.
  - **Disconnect + reconnect**: client `_mp_stop`, `_mp_join` again; reconnection `connected()`, new id; snapshots flow after reconnect; host removes stale `mp_peers`, `mp_tx_last`, `mp_sleep_votes`, remote avatar hidden, `remote_down=false`.
  - **Host exit**: host `_mp_stop`; client detects `multiplayer_peer == null` / `CONNECTION_DISCONNECTED`; client-side auto-reconnect attempts occur only in client reconnect mode and ultimately detect server loss; host `_mp_stop` clears `mp_peers`, `mp_host_addr`, `mp_down`, `mp_revive_progress`, `remote_avatar`. Client returns to playable local state / reconnect menu per baseline; no fake host recovery.
  - **Personal inventory** per peer; shared `chest_storage`; saved/load restore interactions unaffected; no stale `producers`, dynamic obstacles, temp built items per run beyond `_reset_run`; LAN placed `dynamic` obstacles per `_add_obstacle` tagging.

## Automated evidence (loopback, two separate OS processes on one VM; rendering disabled)
- Command (orchestrator runs host + `--client --ip=127.0.0.1`, `LAN_SYNC_DIR`, phase sentinels; host prints `MP_HOST address=... port=4242`; firewall not required on loopback).
- Host log: `docs/V54_EVIDENCE/lan_loopback_host.txt`
- Client log: `docs/V54_EVIDENCE/lan_loopback_client.txt`
- Final combined result at time of writing: **all printed checks true**, incl. `remote_pos_moved`, `remote_facing`, `remote_anim=Walk`, `remote_anim_matches_client`, `remote_hp`, `chest_after_deposit=5`, `chest_after_deposit_scrap=7`, `inventory_deposit_cleared`, `chest_after_withdraw_empty`, `inventory_withdrawn`, `remote_down_seen`, `revive_remote_cleared`, `revived`, `revived_health=45`, `reconnected`, `snapshot_flow_after_reconnect`, `host_exit_disconnected`, `host_stopped`.
- `tests/smoke_test.gd` multiplayer checks still PASS (host start, lobby character/ready, clean stop); full suite **217/217**; module **200/200**; fidelity **86**.
- Earlier `docs/V53_LAN_REPORT.md` v5.3 evidence; v5.4 does not replace it.

## Physical two-device checklist (user-side; NOT VERIFIED)
1. Both phones (or one phone + PC) on same Wi-Fi; AP isolation off; UDP 4242 allowed; find host LAN IP (shown in lobby); firewall allow Godot/Frostbound.
2. Host starts; client joins; **lobby** names/ready/character sync; ID/EN language independent per device; start.
3. Move/run/jump on each; pose + rotation + animation visible on other; latency noted; no huge jitter; remote avatar floor snap.
4. Inventory isolation; shared **chest** host-side deposit/withdraw visible on both; revive; ping; sleep vote; kick (host); **disconnect + reconnect**; **host exit**; **client exit**; safe area; Android background return; 30-min session; no duplicated items/chest (seq `mp_tx_seq`, `mp_tx_last` anti-replay); no stale `remote_avatar`; no secret leakage.
5. Report actual measured RTT/jitter/packet loss + Android model + Android version + renderer + router + result per check, **or mark NOT VERIFIED**. No fabricated two-phone test claims.
