// SPDX-License-Identifier: Apache-2.0
import SwiftUI
import ProbeKit

@MainActor
func probe_SwiftUI_FirstAppInventory_compile_LocalizedStringKey_init__stringInterpolation(_ r: Recorder) {
    let reference = {
        let value = LocalizedStringKey.StringInterpolation(literalCapacity: 0, interpolationCount: 0)
        let _: LocalizedStringKey = LocalizedStringKey(stringInterpolation: value)
    }
    _ = reference
    r.record("compiles", true)
}
