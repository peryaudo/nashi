// SPDX-License-Identifier: Apache-2.0
import SwiftUI
import ProbeKit

@MainActor
func probe_SwiftUI_FirstAppInventory_navigation_path_is_empty_after_copy_append(_ r: Recorder) {
    let original = NavigationPath()
    var copy = original
    copy.append(11)
    r.record("originalIsEmpty", original.isEmpty)
    r.record("copyIsEmpty", copy.isEmpty)
}
