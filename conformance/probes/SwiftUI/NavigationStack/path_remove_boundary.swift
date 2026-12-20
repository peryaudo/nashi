// SPDX-License-Identifier: Apache-2.0
import SwiftUI
import ProbeKit

@MainActor
func probe_SwiftUI_NavigationStack_path_remove_boundary(_ r: Recorder) {
    var empty = NavigationPath()
    empty.removeLast(0)
    var single = NavigationPath([4])
    single.removeLast()
    var pair = NavigationPath([4, 5])
    pair.removeLast(2)
    r.record("counts", [empty.count, single.count, pair.count])
    r.record("empty", [empty.isEmpty, single.isEmpty, pair.isEmpty])
}
