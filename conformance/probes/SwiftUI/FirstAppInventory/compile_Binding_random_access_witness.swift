// SPDX-License-Identifier: Apache-2.0
import SwiftUI
import ProbeKit

@MainActor
func probe_SwiftUI_FirstAppInventory_compile_Binding_random_access_witness(_ r: Recorder) {
    func reference<V: MutableCollection & RandomAccessCollection>(_ value: Binding<V>) -> Int {
        let start: V.Index = value.startIndex
        let end: V.Index = value.index(start, offsetBy: 1)
        return value.distance(from: start, to: end)
    }
    let typed = { (value: Binding<[Int]>) -> Int in reference(value) }
    _ = typed
    r.record("compiles", true)
}
