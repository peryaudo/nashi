// SPDX-License-Identifier: Apache-2.0
// Compile probe: CGFloat.signalingNaN, static var signalingNaN: CGFloat { get }.
import Foundation
import ProbeKit

func probe_Foundation_CGFloat_compile_signalingNaN(_ r: Recorder) {
    let v: CGFloat = CGFloat.signalingNaN
    _ = v
    r.record("compiles", true)
}
