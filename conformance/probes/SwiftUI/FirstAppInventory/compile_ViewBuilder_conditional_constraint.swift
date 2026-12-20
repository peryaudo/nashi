// SPDX-License-Identifier: Apache-2.0
import SwiftUI
import ProbeKit

@MainActor
func probe_SwiftUI_FirstAppInventory_compile_ViewBuilder_conditional_constraint(_ r: Recorder) {
    func reference<A, B>(_ value: A, other: B.Type) -> _ConditionalContent<A, B> {
        ViewBuilder.buildEither(first: value)
    }
    let typed = { () -> _ConditionalContent<Int, Int> in reference(1, other: Int.self) }
    _ = typed
    r.record("compiles", true)
}
