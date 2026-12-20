<!-- SPDX-License-Identifier: Apache-2.0 -->
# Known gaps: SwiftData/FirstAppInventory

All 58 public witnesses have oracle goldens. The completed Query declaration
run reported 58/58 PASS, including the key-path and sort-descriptor initializer, macro, wrapped value,
type and conformance witnesses. There are no remaining failing public probes
in this area. Runtime store and query behavior remains deferred to the owning
areas.

## Undocumented member

- `ModelConfiguration.name` has no documentation page of its own (404 on 2026-12-19). Its `api-docs`
  entry is the witness of the documented requirement `DataStoreConfiguration.name`; its availability on
  `ModelConfiguration` itself is not documented. See `docs/spec/SwiftData/FirstAppInventory.md`.
