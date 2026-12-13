// SPDX-License-Identifier: Apache-2.0
// Compile probe: IndexPath.ArrayLiteralElement.
import Foundation
import ProbeKit

func probe_Foundation_IndexPath_compile_typealias_ArrayLiteralElement(_ r: Recorder) {
    func same<T>(_: T.Type, _: T.Type) {}
    same(IndexPath.ArrayLiteralElement.self, Int.self)
    r.record("compiles", true)
}
