// SPDX-License-Identifier: Apache-2.0
// Compile probe: CGFloat.magnitude, var magnitude: CGFloat { get }.
import Foundation
import ProbeKit

func probe_Foundation_CGFloat_compile_magnitude(_ r: Recorder) {
    let k: KeyPath<CGFloat, CGFloat> = \CGFloat.magnitude
    r.record("writable", k is WritableKeyPath<CGFloat, CGFloat>)
}
