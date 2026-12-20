// SPDX-License-Identifier: Apache-2.0
import SwiftUI
import ProbeKit

@MainActor
func probe_SwiftUI_FirstAppInventory_compile_Path_addRect(_ r: Recorder) {
    let reference = {
        var path = Path()
        let rect = CGRect(x: 1, y: 2, width: 3, height: 4)
        path.addRect(rect)
        path.addRect(rect, transform: .identity)
    }
    _ = reference
    r.record("compiles", true)
}
