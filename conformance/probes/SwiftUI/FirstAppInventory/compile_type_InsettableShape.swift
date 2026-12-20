// SPDX-License-Identifier: Apache-2.0
import SwiftUI
import ProbeKit

@MainActor
func probe_SwiftUI_FirstAppInventory_compile_type_InsettableShape(_ r: Recorder) {
    func require<T: InsettableShape>(_ type: T.Type) {}
    let _: (any InsettableShape).Type = (any InsettableShape).self
    r.record("compiles", true)
}
