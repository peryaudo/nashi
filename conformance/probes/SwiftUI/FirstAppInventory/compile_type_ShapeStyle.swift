// SPDX-License-Identifier: Apache-2.0
import SwiftUI
import ProbeKit

@MainActor
func probe_SwiftUI_FirstAppInventory_compile_type_ShapeStyle(_ r: Recorder) {
    func require<T: ShapeStyle>(_ type: T.Type) {}
    let _: (any ShapeStyle).Type = (any ShapeStyle).self
    r.record("compiles", true)
}
