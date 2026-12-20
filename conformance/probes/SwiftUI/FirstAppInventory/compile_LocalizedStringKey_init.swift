// SPDX-License-Identifier: Apache-2.0
import SwiftUI
import ProbeKit

@MainActor
func probe_SwiftUI_FirstAppInventory_compile_LocalizedStringKey_init(_ r: Recorder) {
    let reference = {
        let _: LocalizedStringKey = LocalizedStringKey(String("test"))
    }
    _ = reference
    r.record("compiles", true)
}
