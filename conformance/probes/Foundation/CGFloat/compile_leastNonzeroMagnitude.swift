// SPDX-License-Identifier: Apache-2.0
// Compile probe: CGFloat.leastNonzeroMagnitude, static var leastNonzeroMagnitude: CGFloat { get }.
import Foundation
import ProbeKit

func probe_Foundation_CGFloat_compile_leastNonzeroMagnitude(_ r: Recorder) {
    let v: CGFloat = CGFloat.leastNonzeroMagnitude
    _ = v
    r.record("compiles", true)
}
