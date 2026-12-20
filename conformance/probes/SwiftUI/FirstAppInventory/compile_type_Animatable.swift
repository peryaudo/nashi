// SPDX-License-Identifier: Apache-2.0
import SwiftUI
import ProbeKit

@MainActor
func probe_SwiftUI_FirstAppInventory_compile_type_Animatable(_ r: Recorder) {
    func require<T: Animatable>(_ type: T.Type) {}
    let _: (any Animatable).Type = (any Animatable).self
    r.record("compiles", true)
}
