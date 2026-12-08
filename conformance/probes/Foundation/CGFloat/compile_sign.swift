// SPDX-License-Identifier: Apache-2.0
// Compile probe: CGFloat.sign, var sign: FloatingPointSign { get }.
import Foundation
import ProbeKit

func probe_Foundation_CGFloat_compile_sign(_ r: Recorder) {
    let k: KeyPath<CGFloat, FloatingPointSign> = \CGFloat.sign
    r.record("writable", k is WritableKeyPath<CGFloat, FloatingPointSign>)
}
