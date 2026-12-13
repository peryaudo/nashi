// SPDX-License-Identifier: Apache-2.0
// Compile probe: IndexPath.Index.
import Foundation
import ProbeKit

func probe_Foundation_IndexPath_compile_typealias_Index(_ r: Recorder) {
    func same<T>(_: T.Type, _: T.Type) {}
    same(IndexPath.Index.self, Array<Int>.Index.self)
    r.record("compiles", true)
}
