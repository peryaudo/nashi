// SPDX-License-Identifier: Apache-2.0
import SwiftUI
import ProbeKit

@MainActor
func probe_SwiftUI_FirstAppInventory_compile_Text_init_stringProtocol(_ r: Recorder) {
    let reference = {
        let _: Text = Text(String("Text"))
    }
    _ = reference
    r.record("compiles", true)
}
