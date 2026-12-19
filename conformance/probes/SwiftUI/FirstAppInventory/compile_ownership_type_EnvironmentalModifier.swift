// SPDX-License-Identifier: Apache-2.0
import SwiftUI
import ProbeKit

@MainActor
func probe_SwiftUI_FirstAppInventory_compile_ownership_type_EnvironmentalModifier(_ r: Recorder) {
    let _: (any SwiftUI.EnvironmentalModifier).Type = (any SwiftUI.EnvironmentalModifier).self
    r.record("compiles", true)
}
