// SPDX-License-Identifier: Apache-2.0
import SwiftUI
import ProbeKit

@MainActor
func probe_SwiftUI_Searchable_compile_environment_search(_ r: Recorder) {
    let active: KeyPath<EnvironmentValues, Bool> = \.isSearching
    let dismiss: KeyPath<EnvironmentValues, DismissSearchAction> = \.dismissSearch
    _ = active
    _ = dismiss
    r.record("compiles", true)
}
