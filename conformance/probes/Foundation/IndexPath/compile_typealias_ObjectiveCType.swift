// SPDX-License-Identifier: Apache-2.0
// Compile probe: IndexPath._ObjectiveCType.
import Foundation
import ProbeKit

func probe_Foundation_IndexPath_compile_typealias_ObjectiveCType(_ r: Recorder) {
    func same<T>(_: T.Type, _: T.Type) {}
    same(IndexPath._ObjectiveCType.self, NSIndexPath.self)
    r.record("compiles", true)
}
