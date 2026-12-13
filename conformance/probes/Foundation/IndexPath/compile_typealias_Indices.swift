// SPDX-License-Identifier: Apache-2.0
// Compile probe: IndexPath.Indices.
import Foundation
import ProbeKit

func probe_Foundation_IndexPath_compile_typealias_Indices(_ r: Recorder) {
    func same<T>(_: T.Type, _: T.Type) {}
    same(IndexPath.Indices.self, DefaultIndices<IndexPath>.self)
    r.record("compiles", true)
}
