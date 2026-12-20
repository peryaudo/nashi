// SPDX-License-Identifier: Apache-2.0
import SwiftUI
import ProbeKit

@MainActor
func probe_SwiftUI_FirstAppInventory_compile_type_PickerStyle(_ r: Recorder) {
    func require<T: PickerStyle>(_ type: T.Type) {}
    let _: (any PickerStyle).Type = (any PickerStyle).self
    r.record("compiles", true)
}
