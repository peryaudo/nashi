// SPDX-License-Identifier: Apache-2.0
import SwiftUI
import ProbeKit

@MainActor
func probe_SwiftUI_FirstAppInventory_compile_type_ProgressViewStyle(_ r: Recorder) {
    func require<T: ProgressViewStyle>(_ type: T.Type) {}
    let _: (any ProgressViewStyle).Type = (any ProgressViewStyle).self
    r.record("compiles", true)
}
