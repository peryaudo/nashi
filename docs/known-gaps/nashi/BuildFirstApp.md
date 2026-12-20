<!-- SPDX-License-Identifier: Apache-2.0 -->
# Known gaps: nashi/BuildFirstApp

`nashi build apps/clean-architecture-swiftui/src` compiles the pinned
`EnvironmentOverrides` dependency, processes the application target's resources
and reaches type-checking of the application. It exits 3 at the two-argument
`onChange` closure in `CountriesListView.swift`. A separate target compiler
check confirms `NavigationPath.isEmpty` is undeclared, and that the documented
two-argument `onChange(of:initial:_:)` resolves when its closure has no missing
member. `NavigationPath.isEmpty` has no entry in `api-docs/SwiftUI.json` and
needs its documented declaration and public compile witness before the app can
complete its build.
