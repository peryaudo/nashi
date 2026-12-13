// SPDX-License-Identifier: Apache-2.0
// Compile probe: IndexPath.Element.
import Foundation
import ProbeKit

func probe_Foundation_IndexPath_compile_typealias_Element(_ r: Recorder) {
    func same<T>(_: T.Type, _: T.Type) {}
    same(IndexPath.Element.self, Int.self)
    r.record("compiles", true)
}
