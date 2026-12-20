// SPDX-License-Identifier: Apache-2.0
import SwiftUI
import ProbeKit

@MainActor
func probe_SwiftUI_FirstAppInventory_compile_type_TupleView(_ r: Recorder) {
    _ = TupleView<(Text, Text)>.self
    r.record("compiles", true)
}
