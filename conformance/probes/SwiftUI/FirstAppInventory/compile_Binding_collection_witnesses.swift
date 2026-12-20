// SPDX-License-Identifier: Apache-2.0
import SwiftUI
import ProbeKit

@MainActor
func probe_SwiftUI_FirstAppInventory_compile_Binding_collection_witnesses(_ r: Recorder) {
    let reference = { (binding: Binding<[Int]>) in
        let start: Int = binding.startIndex
        let end: Int = binding.endIndex
        let next: Int = binding.index(after: start)
        let previous: Int = binding.index(before: end)
        let item: Binding<Int> = binding[start]
        let iterator: Binding<[Int]>.Iterator = binding.makeIterator()
        _ = (next, previous, item, iterator)
    }
    _ = reference
    r.record("index", String(describing: Binding<[Int]>.Index.self))
    r.record("element", String(describing: Binding<[Int]>.Element.self))
    r.record("iterator", String(describing: Binding<[Int]>.Iterator.self))
    r.record("indices", String(describing: Binding<[Int]>.Indices.self))
}
