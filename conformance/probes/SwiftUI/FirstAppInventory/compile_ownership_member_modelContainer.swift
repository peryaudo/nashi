// SPDX-License-Identifier: Apache-2.0
import SwiftUI
import ProbeKit
import SwiftData

@MainActor
func probe_SwiftUI_FirstAppInventory_compile_ownership_member_modelContainer(_ r: Recorder) {
    let reference = { (view: SwiftUI.Text, container: SwiftData.ModelContainer) in
        view.modelContainer(container)
    }
    _ = reference
    r.record("compiles", true)
}
