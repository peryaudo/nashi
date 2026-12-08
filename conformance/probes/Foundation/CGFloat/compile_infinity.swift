// SPDX-License-Identifier: Apache-2.0
// Compile probe: CGFloat.infinity, static var infinity: CGFloat { get }.
import Foundation
import ProbeKit

func probe_Foundation_CGFloat_compile_infinity(_ r: Recorder) {
    let v: CGFloat = CGFloat.infinity
    _ = v
    r.record("compiles", true)
}
