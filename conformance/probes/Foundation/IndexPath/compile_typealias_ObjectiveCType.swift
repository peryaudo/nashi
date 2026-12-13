// SPDX-License-Identifier: Apache-2.0
// Compile probe: [IndexPath] to NSArray with `as`.
import Foundation
import ProbeKit

func probe_Foundation_IndexPath_compile_typealias_ObjectiveCType(_ r: Recorder) {
    let f: ([IndexPath]) -> NSArray = { $0 as NSArray }
    _ = f
    r.record("compiles", true)
}
