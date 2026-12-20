// SPDX-License-Identifier: Apache-2.0
import SwiftUI
import ProbeKit

@MainActor
func probe_SwiftUI_FirstAppInventory_compile_ViewBuilder_conditional_type(_ r: Recorder) {
    func first<A: View, B: View>(_ value: A, other: B.Type) -> _ConditionalContent<A, B> {
        ViewBuilder.buildEither(first: value)
    }
    func second<A: View, B: View>(_ value: B, other: A.Type) -> _ConditionalContent<A, B> {
        ViewBuilder.buildEither(second: value)
    }
    let reference = { () -> Void in
        let a: _ConditionalContent<Text, EmptyView> = first(Text("A"), other: EmptyView.self)
        let b: _ConditionalContent<Text, EmptyView> = second(EmptyView(), other: Text.self)
        func view<V: View>(_ value: V) {}
        view(a)
        view(b)
    }
    _ = reference
    r.record("compiles", true)
}
