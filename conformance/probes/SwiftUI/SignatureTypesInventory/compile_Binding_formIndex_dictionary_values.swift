// SPDX-License-Identifier: Apache-2.0
import SwiftUI
import ProbeKit

@MainActor
func probe_SwiftUI_SignatureTypesInventory_compile_Binding_formIndex_dictionary_values(_ r: Recorder) {
    typealias Values = Dictionary<String, Int>.Values
    let reference: (Binding<Values>, inout Binding<Values>.Index) -> Void = { binding, index in
        binding.formIndex(after: &index)
    }
    _ = reference
    r.record("compiles", true)
}
