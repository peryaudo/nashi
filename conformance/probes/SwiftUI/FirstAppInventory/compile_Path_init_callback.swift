// SPDX-License-Identifier: Apache-2.0
import SwiftUI
import ProbeKit

@MainActor
func probe_SwiftUI_FirstAppInventory_compile_Path_init_callback(_ r: Recorder) {
    let reference = {
        let _: Path = Path { $0.addRect(CGRect(x: 0, y: 0, width: 2, height: 3)) }
    }
    _ = reference
    r.record("compiles", true)
}
