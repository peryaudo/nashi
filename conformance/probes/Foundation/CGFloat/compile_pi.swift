// SPDX-License-Identifier: Apache-2.0
// Compile probe: CGFloat.pi, static var pi: CGFloat { get }.
import Foundation
import ProbeKit

func probe_Foundation_CGFloat_compile_pi(_ r: Recorder) {
    let v: CGFloat = CGFloat.pi
    _ = v
    r.record("compiles", true)
}
