// SPDX-License-Identifier: Apache-2.0
import SwiftUI
import ProbeKit

@MainActor
func probe_SwiftUI_FirstAppInventory_compile_SearchFieldPlacement_automatic(_ r: Recorder) {
    let reference = {
        let _: SearchFieldPlacement = SearchFieldPlacement.automatic
    }
    _ = reference
    r.record("compiles", true)
}
