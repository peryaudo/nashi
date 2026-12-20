// SPDX-License-Identifier: Apache-2.0
import SwiftUI
import ProbeKit

private nonisolated func reference(_ value: TupleView<(Text, Text)>) -> TupleView<(Text, Text)>.Body {
    value.body
}

@MainActor
func probe_SwiftUI_WitnessInventory_compile_nonisolated_TupleView(_ r: Recorder) {
    let read: (TupleView<(Text, Text)>) -> TupleView<(Text, Text)>.Body = reference
    _ = read
    r.record("compiles", true)
}
