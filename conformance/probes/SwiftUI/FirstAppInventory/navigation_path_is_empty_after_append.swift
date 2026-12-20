// SPDX-License-Identifier: Apache-2.0
import SwiftUI
import ProbeKit

@MainActor
func probe_SwiftUI_FirstAppInventory_navigation_path_is_empty_after_append(_ r: Recorder) {
    var path = NavigationPath()
    path.append(7)
    r.record("isEmpty", path.isEmpty)
}
