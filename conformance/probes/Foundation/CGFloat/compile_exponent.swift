// SPDX-License-Identifier: Apache-2.0
// Compile probe: CGFloat.exponent, var exponent: Int { get }.
import Foundation
import ProbeKit

func probe_Foundation_CGFloat_compile_exponent(_ r: Recorder) {
    let k: KeyPath<CGFloat, Int> = \CGFloat.exponent
    r.record("writable", k is WritableKeyPath<CGFloat, Int>)
}
