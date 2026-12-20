// SPDX-License-Identifier: Apache-2.0
import SwiftUI
import ProbeKit

@MainActor
func probe_SwiftUI_FirstAppInventory_navigation_path_is_empty_initial(_ r: Recorder) {
    r.record("isEmpty", NavigationPath().isEmpty)
}
