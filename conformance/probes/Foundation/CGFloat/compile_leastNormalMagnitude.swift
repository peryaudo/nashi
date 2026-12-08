// SPDX-License-Identifier: Apache-2.0
// Compile probe: CGFloat.leastNormalMagnitude, static var leastNormalMagnitude: CGFloat { get }.
import Foundation
import ProbeKit

func probe_Foundation_CGFloat_compile_leastNormalMagnitude(_ r: Recorder) {
    let v: CGFloat = CGFloat.leastNormalMagnitude
    _ = v
    r.record("compiles", true)
}
