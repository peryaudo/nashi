<!-- SPDX-License-Identifier: Apache-2.0 -->
# Known gaps: Network/PathMonitor

The memo is `docs/spec/Network/PathMonitor.md`. `api-docs/Network.json` holds every member that the pages of
`NWPathMonitor` and `NWPath` list, read on 2026-12-23.

## Declared, not implemented

Each traps through `nashiUnimplemented`.

- `NWPath.==`, and so the `Equatable` comparison of two paths.
- `debugDescription` of `NWPathMonitor` and of `NWPath`, and so printing them.

## Not declared

- Of `NWPathMonitor`: `init(requiredInterfaceType:)`, `init(prohibitedInterfaceTypes:)`, `queue`,
  `ethernetChannel` (macOS only), `Iterator` and the `AsyncSequence` conformance (`for await path in monitor`).
- Of `NWPath`: `usesInterfaceType(_:)`, `availableInterfaces`, `gateways`, `supportsIPv4`, `supportsIPv6`,
  `supportsDNS`, `isConstrained`, `isExpensive`, `localEndpoint`, `remoteEndpoint`, `isUltraConstrained`,
  `linkQuality` with `LinkQuality`, `unsatisfiedReason` with `UnsatisfiedReason`, `wifiAware`.
- The types `NWInterface`, `NWInterface.InterfaceType` and `NWEndpoint`, which belong to no area yet.

## Compile probes of members not declared

`Network/PathMonitor/compile_path_members_beside` references the members of `NWPath` above and the two
initializers of `NWPathMonitor` that take interface types. It waits for `NWInterface` (and `NWEndpoint`), types of
no area yet. `compile_path_wifi_aware` waits for the module `WiFiAware`, which declares `WAPath` and which the
target lacks. Neither is expected to build on the target.

`compile_monitor_members_beside` references `queue`, the `AsyncSequence` conformance and `Iterator`, which name
only types of this area. It is owed by this area: those three are to be declared, each trapping with its name.

## Behavior

- `nashi network offline|online` changes what the path monitor reports only. It says nothing here about whether
  requests of `URLSession` fail while offline.
- Nashi has no interfaces, costs or constraints of a path, and never reports `requiresConnection`.
- Whether `import Network` alone makes the names of Dispatch and Foundation visible is not known from the pages
  read; the module imports Dispatch for its signatures and does not re-export it.
