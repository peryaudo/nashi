// SPDX-License-Identifier: Apache-2.0
// Compile probe: [NSIndexPath] to [IndexPath] with `as`.
import Foundation
import ProbeKit

func probe_Foundation_IndexPath_compile_conformance_IndexPath_ObjectiveCBridgeable(_ r: Recorder) {
    let f: ([NSIndexPath]) -> [IndexPath] = { $0 as [IndexPath] }
    _ = f
    r.record("compiles", true)
}
