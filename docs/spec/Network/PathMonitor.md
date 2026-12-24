<!-- SPDX-License-Identifier: Apache-2.0 -->
# Network/PathMonitor

`NWPathMonitor`, the part of `NWPath` that carries the status, and `NWPath.Status`.

## Sources

Read 2026-12-23, one page at a time, in their JSON form under
`https://developer.apple.com/tutorials/data/documentation/network/...`.
`N` stands for `https://developer.apple.com/documentation/network`, `M` for `N/nwpathmonitor`, `P` for `N/nwpath`.

| Tag | Page |
|---|---|
| [monitor] | M |
| [init] | M/init() |
| [start] | M/start(queue:) |
| [current] | M/currentpath |
| [handler] | M/pathupdatehandler |
| [cancel] | M/cancel() |
| [queue] | M/queue |
| [path] | P |
| [status] | P/status-swift.property |
| [statuses] | P/status-swift.enum, with its three cases |
| [wwdc] | https://developer.apple.com/videos/play/wwdc2018/715/ (the passage on the path monitor) |

The other member pages of the two types, and those of the nested types, were read for their declarations only.
Each is the `url` of its entry in `api-docs/Network.json`. The pages of the monitor's members give a
one-line summary and a declaration and no discussion.

## Scope

`NWPathMonitor()`, `start(queue:)`, `cancel()`, `currentPath`, `pathUpdateHandler`, `NWPath.status` and the
cases of `NWPath.Status`. Everything else of the two types is named in
[the gaps file](../../known-gaps/Network/PathMonitor.md).

## Documented behavior

- D1. A monitor observes the network and reports its changes [monitor]. `init()` observes all interface types [init].
- D2. `start(queue:)` begins monitoring and names the queue on which path events are delivered [start] [queue].
- D3. `currentPath` is the path the monitor currently observes [current]. The page declares it with a getter and a
  setter; this is to be confirmed by a compile probe (U11).
- D4. `pathUpdateHandler` is an optional `@Sendable` closure that receives path updates [handler]. The monitor tells
  its user when the available networks change [wwdc].
- D5. `cancel()` stops path updates [cancel].
- D6. `status` says whether connections can use the path [status]. `satisfied`: the path can carry connections and
  data. `unsatisfied`: it cannot be used. `requiresConnection`: not available now, but making a connection may bring
  it up [statuses].

## Nashi's behavior

These are decisions for Nashi's session (the item's goal; PROMPT.md §8.1 `nashi network offline|online`), not
answers of iOS. The oracle cannot take the simulator off its network (PROMPT.md §2.4.2), so no golden can show them.

- N1. A session is online when it starts. Online, the path's status is `satisfied`.
- N2. `nashi network offline` makes the status `unsatisfied`; `nashi network online` makes it `satisfied`. The state
  belongs to the session and lasts until it ends or the other command is given. Repeating the present state changes
  nothing and calls no handler.
- N3. Each change reaches every monitor that has been started and not cancelled: its `currentPath` gives the new
  path, and its handler, if set, is called once with that path on its queue, before the command reports the session
  settled.
- N4. A monitor started while the session is offline sees `unsatisfied` from the start.
- N5. Nashi never produces `requiresConnection`; the case exists so that an app's `switch` compiles.
- N6. What iOS does at the start of a monitor, before it and after `cancel()` follows the answers to U1 to U9, and
  applies to an offline session with `unsatisfied` in place of the status observed.

## Unspecified: confirm with a probe

The host's simulator has a network, so a probe sees the online answers only.

- U1. `currentPath.status` of a new monitor before `start(queue:)`: `satisfied`, `unsatisfied` or
  `requiresConnection`.
- U2. Whether a handler set before `start(queue:)` is called without any change of the network, and how often in a
  bounded wait of a second or two: never, once, or more.
- U3. Whether that call is on the given queue (tested with a queue-specific key), and whether it can happen before
  `start(queue:)` returns (compare the order with a mark made after the call returns, on the same serial queue and
  from another thread).
- U4. `currentPath.status` right after `start(queue:)` returns, and inside the handler compared with the argument's.
- U5. A handler set after `start(queue:)`, once the path has been delivered to nobody: whether it receives the
  present path, or nothing until a change.
- U6. After `cancel()`: whether a call already due or any later call reaches the handler; what `currentPath.status`
  gives (the last status, or that of U1); whether `pathUpdateHandler` is still non-nil.
- U7. `cancel()` of a never-started monitor, and a second `cancel()`: return, or the process ends.
- U8. `start(queue:)` after `cancel()`, and a second `start(queue:)` with the same or another queue: whether the
  process goes on, and if it does, whether the handler is called again and on which queue.
- U9. Two started monitors: whether each gets its own call.
- U10. The status a started monitor reports on the simulator (expected to agree with N1).
- U11. Compile probes: `currentPath` assigned to (D3); the handler's type as declared in D4;
  the conformances listed in `api-docs/Network.json`.

## Probes

Public probes are under `conformance/probes/Network/PathMonitor/`.

| Point | Probes |
|---|---|
| U1 | `new_monitor_state` |
| U2 | `first_delivery_count` |
| U3 | `delivery_queue` |
| U4, U10 | `status_after_delivery` |
| U5 | `handler_set_after_start` |
| U6 | `cancel_before_delivery`, `state_after_cancel` |
| U7 | `cancel_without_start`, `cancel_twice` |
| U8 | `start_after_cancel`, `start_twice_other_queue` |
| U9 | `two_monitors` |
| U11 | `compile_current_path_assignment`, `compile_monitor_members`, `compile_conformances` |

`status_values` and `compile_status_cases` observe the cases of `NWPath.Status`. `compile_monitor_members_beside`,
`compile_path_members_beside` and `compile_path_wifi_aware` check the signatures of the members out of scope.
`NWPath.wifiAware` needs `import WiFiAware`: with `Network` alone the oracle's compiler finds no such member
(oracle observation), and its type is `WiFiAware.WAPath` (P/wifiaware).

The probes drive the run loop and wait at most 0.8 s in real time. A count of calls is what arrived in that wait.

## Not probed

The offline behavior (N2 to N4) is checked by tests of Nashi's own.
