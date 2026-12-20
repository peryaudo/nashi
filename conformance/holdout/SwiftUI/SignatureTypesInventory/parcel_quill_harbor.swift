// SPDX-License-Identifier: Apache-2.0
import SwiftUI
import ProbeKit

@MainActor
func probe_SwiftUI_SignatureTypesInventory_parcel_quill_harbor(_ r: Recorder) {
    func genericReference<Value: MutableCollection>(_ type: Value.Type) {
        let reference: (Binding<Value>, inout Binding<Value>.Index) -> Void = { binding, index in
            binding.formIndex(after: &index)
        }
        _ = reference
    }

    let reference: (Binding<ArraySlice<String>>, inout Binding<ArraySlice<String>>.Index) -> Void = { binding, index in
        binding.formIndex(after: &index)
    }
    _ = reference
    r.record("compiles", true)
}
