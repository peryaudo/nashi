// SPDX-License-Identifier: Apache-2.0
// Compile probe: the protocols named by the conformances.
import Foundation
import ProbeKit

func probe_Foundation_IndexPath_compile_conformance_IndexPath_ObjectiveCBridgeable(_ r: Recorder) {
    func need<T: _ObjectiveCBridgeable>(_: T.Type) {}
    need(IndexPath.self)
    r.record("compiles", true)
}
