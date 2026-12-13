// SPDX-License-Identifier: Apache-2.0
// Compile probe: IndexPath.ReferenceType.
import Foundation
import ProbeKit

func probe_Foundation_IndexPath_compile_typealias_ReferenceType(_ r: Recorder) {
    func same<T>(_: T.Type, _: T.Type) {}
    same(IndexPath.ReferenceType.self, NSIndexPath.self)
    r.record("compiles", true)
}
