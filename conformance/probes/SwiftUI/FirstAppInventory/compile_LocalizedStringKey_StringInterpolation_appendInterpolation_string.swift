// SPDX-License-Identifier: Apache-2.0
import SwiftUI
import ProbeKit

@MainActor
func probe_SwiftUI_FirstAppInventory_compile_LocalizedStringKey_StringInterpolation_appendInterpolation_string(_ r: Recorder) {
    let reference = {
        var value = LocalizedStringKey.StringInterpolation(literalCapacity: 4, interpolationCount: 1)
        value.appendInterpolation(String("test"))
    }
    _ = reference
    r.record("compiles", true)
}
