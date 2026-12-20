// SPDX-License-Identifier: Apache-2.0
import SwiftUI
import ProbeKit

@MainActor
func probe_SwiftUI_FirstAppInventory_compile_ViewBuilder_conditional_constraint(_ r: Recorder) {
    func reference<A: View, B: View>(_ value: A, other: B.Type) -> _ConditionalContent<A, B> {
        ViewBuilder.buildEither(first: value)
    }
    let typed = { () -> _ConditionalContent<Text, EmptyView> in reference(Text("Content"), other: EmptyView.self) }
    _ = typed
    r.record("compiles", true)
}
