// SPDX-License-Identifier: Apache-2.0
import SwiftUI
import ProbeKit

@MainActor
func probe_SwiftUI_FirstAppInventory_compile_StringInterpolation_init(_ r: Recorder) {
    let reference = { (literalCapacity: Int, interpolationCount: Int) -> LocalizedStringKey.StringInterpolation in
        LocalizedStringKey.StringInterpolation(literalCapacity: literalCapacity, interpolationCount: interpolationCount)
    }
    _ = reference
    r.record("compiles", true)
}
