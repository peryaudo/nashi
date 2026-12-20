// SPDX-License-Identifier: Apache-2.0
import SwiftUI
import ProbeKit

@MainActor
func probe_SwiftUI_FirstAppInventory_compile_type_ListStyle(_ r: Recorder) {
    func require<T: ListStyle>(_ type: T.Type) {}
    let _: (any ListStyle).Type = (any ListStyle).self
    r.record("compiles", true)
}
