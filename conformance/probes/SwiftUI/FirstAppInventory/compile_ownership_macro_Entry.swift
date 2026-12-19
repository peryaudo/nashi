// SPDX-License-Identifier: Apache-2.0
import SwiftUI
import ProbeKit

extension SwiftUI.EnvironmentValues {
    @SwiftUI.Entry var firstAppOwnershipEntry: Int = 0
}

@MainActor
func probe_SwiftUI_FirstAppInventory_compile_ownership_macro_Entry(_ r: Recorder) {
    let reference = { (values: SwiftUI.EnvironmentValues) in values.firstAppOwnershipEntry }
    _ = reference
    r.record("compiles", true)
}
