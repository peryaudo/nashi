<!-- SPDX-License-Identifier: Apache-2.0 -->
# Built resources

- A successful `UIColor(named:)` lookup from a built asset catalog has not
  been verified against the oracle. The current oracle host has no compiled
  asset-catalog fixture in its main bundle. `nashi/NamedColorOnOracle` tracks
  that observation after `harness/oracle-app-launch-log`.
- Interpolation overloads for localization types belong to their declaring
  areas. Resource integration uses a plain localized format key and formats
  the returned string afterwards. See `docs/spec/Foundation/LocalizedStrings.md`
  for the outstanding interpolation declarations.
