// SPDX-License-Identifier: Apache-2.0
import SwiftUI
import ProbeKit

@MainActor
func probe_SwiftUI_WitnessInventory_compile_NavigationPath_equal(_ r: Recorder) {
    let reference: (NavigationPath, NavigationPath) -> Bool = NavigationPath.==
    _ = reference
    r.record("compiles", true)
}
