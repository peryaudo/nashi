// SPDX-License-Identifier: Apache-2.0
import SwiftUI
import ProbeKit

private struct NavigationPathHashableValue: Hashable {
    let id: Int
}

@MainActor
func probe_SwiftUI_FirstAppInventory_navigation_path_is_empty_after_hashable_append(_ r: Recorder) {
    var path = NavigationPath()
    path.append(NavigationPathHashableValue(id: 3))
    r.record("isEmpty", path.isEmpty)
}
