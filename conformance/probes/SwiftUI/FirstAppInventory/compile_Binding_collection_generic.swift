// SPDX-License-Identifier: Apache-2.0
import SwiftUI
import ProbeKit

@MainActor
func probe_SwiftUI_FirstAppInventory_compile_Binding_collection_generic(_ r: Recorder) {
    func forward<V: MutableCollection>(_ value: Binding<V>) -> Binding<V.Element> {
        let start: V.Index = value.startIndex
        let end: V.Index = value.endIndex
        let _: V.Index = value.index(after: start)
        let _: V.Index = end
        return value[start]
    }
    func backward<V: MutableCollection & BidirectionalCollection>(_ value: Binding<V>) -> V.Index {
        value.index(before: value.endIndex)
    }
    let reference = { (value: Binding<[Int]>) in
        let _: Binding<Int> = forward(value)
        let _: Int = backward(value)
    }
    _ = reference
    r.record("compiles", true)
}
