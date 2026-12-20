// SPDX-License-Identifier: Apache-2.0
import SwiftUI
import ProbeKit

@MainActor
func probe_SwiftUI_FirstAppInventory_compile_NavigationPath_append_codable(_ r: Recorder) {
    let reference = {
        var path = NavigationPath()
        path.append(3)
    }
    _ = reference
    r.record("compiles", true)
}
