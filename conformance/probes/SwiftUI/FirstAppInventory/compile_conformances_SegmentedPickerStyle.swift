// SPDX-License-Identifier: Apache-2.0
import SwiftUI
import ProbeKit

@MainActor
func probe_SwiftUI_FirstAppInventory_compile_conformances_SegmentedPickerStyle(_ r: Recorder) {
    let compile = {
        func require0<T: PickerStyle>(_ type: T.Type) {}
        require0(SegmentedPickerStyle.self)
    }
    _ = compile
    r.record("compiles", true)
}
