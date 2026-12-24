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
  setter (U11).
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
  path, and its handler, if set, is called once with that path on its queue. The command reports success after those
  calls have returned.
- N4. A monitor started while the session is offline sees `unsatisfied` from the start.
- N5. Nashi never produces `requiresConnection`; the case exists so that an app's `switch` compiles.
- N6. What iOS does at the start of a monitor, before it and after `cancel()` follows the answers to U1 to U9, and
  applies to an offline session with `unsatisfied` in place of the status observed.

## Unspecified, answered by the oracle

The host's simulator has a network, so a probe sees the online answers only. Probe names are under
`Network/PathMonitor/`.

- U1. A new monitor that is not started gives `unsatisfied`, and has no handler (`new_monitor_state`).
- U2. A handler set before `start(queue:)` is called once without any change of the network (`first_delivery_count`).
- U3. The call is on the given queue, and none has happened when `start(queue:)` returns on a serial queue that is
  still busy with the caller (`delivery_queue`).
- U4. With the queue suspended, `currentPath.status` right after `start(queue:)` is `unsatisfied`. Inside the handler
  the argument's status and `currentPath.status` are both `satisfied`, as is `currentPath.status` later
  (`status_after_delivery`).
- U5. A handler set after `start(queue:)`, once the path has been delivered to nobody, is not called without a change.
  Nor is one set while that first delivery still waits on a suspended queue (`handler_set_after_start`): a delivery
  calls the handler that was set when it was queued.
- U6. A delivery already due when `cancel()` is called still reaches the handler, and `currentPath.status` reads
  `satisfied` before and after it (`cancel_before_delivery`). After `cancel()` of a started monitor the status stays
  `satisfied`, `pathUpdateHandler` reads nil and no later call arrives. A handler set then reads back and is not called
  (`state_after_cancel`).
- U7. `cancel()` of a never-started monitor returns, leaves the handler in place and the status `unsatisfied`
  (`cancel_without_start`). A second `cancel()` returns, and `satisfied` is read right after a start and two cancels
  (`cancel_twice`).
- U8. `start(queue:)` after `cancel()` of a started monitor returns and calls nothing (`start_after_cancel`). After
  `cancel()` of a never-started one it starts the monitor, which calls its handler with `satisfied`
  (`cancel_without_start`). A second `start(queue:)` with another queue returns and calls nothing
  (`start_twice_other_queue`).
- U9. Each of two started monitors gets its own call (`two_monitors`).
- U10. A started monitor reports `satisfied` on the simulator (`status_after_delivery`), as N1 says.
- U11. `currentPath` can be assigned to (`compile_current_path_assignment`); the handler's type and the conformances
  compile as listed (`compile_monitor_members`, `compile_conformances`). A path assigned to the `currentPath` of an
  idle monitor is the one it then reads (`status_after_delivery`).
- A started monitor that the app no longer references is still there when its first delivery calls the handler
  (`first_delivery_count`).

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

`status_values` and `compile_status_cases` observe the cases of `NWPath.Status`. The signatures of the members out
of scope are checked by `compile_monitor_members_beside` (`queue`, `AsyncSequence`, `Iterator`),
`compile_path_members_beside` (the other members of `NWPath` and the initializers that take interface types) and
`compile_path_wifi_aware`.
`queue`, the `AsyncSequence` conformance and `Iterator` are declared and trap. The pages of the monitor and of its
iterator list no `makeAsyncIterator()` or `next()`; `api-docs/Network.json` holds both as what the two documented
conformances require, under the URL of the page that names the conformance.
`NWPath.wifiAware` needs `import WiFiAware`: with `Network` alone the oracle's compiler finds no such member
(oracle observation), and its type is `WiFiAware.WAPath` (P/wifiaware).

Further cases share the probe of the nearest behavior, since the item allows 20 public probes:

| Case | Probe |
|---|---|
| A handler set after `start(queue:)` while the first delivery waits on a suspended queue (U5) | `handler_set_after_start` |
| `currentPath.status` after `cancel()` with the first delivery waiting (U6) | `cancel_before_delivery` |
| A handler set after `cancel()` of a started monitor (U6) | `state_after_cancel` |
| `start(queue:)` after `cancel()` of a never-started monitor (U8) | `cancel_without_start` |
| A started monitor that the app no longer references | `first_delivery_count` |
| A path assigned to `currentPath` (D3) | `status_after_delivery` |

The probes drive the run loop and wait at most 0.8 s in real time. A count of calls is what arrived in that wait.

## Not probed

The offline behavior (N2 to N4) is checked by `BuildTests.test_network_command_changes_what_path_monitors_report`.

Nashi's choices where no source decides, with the input that would settle each:

- A started monitor stays alive, and hears later changes, until it is cancelled. Release it, change the network on a
  device and record the calls.
- A handler set right after `start(queue:)` on a queue that is not suspended is not called for the first path, as on a
  suspended one. Start, set the handler at once, wait.
- A delivery still waiting when `cancel()` is called leaves `currentPath` as `cancel()` set it. Only a change of the
  network between the start and the cancel could tell the two apart, on a device.
