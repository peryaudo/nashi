// SPDX-License-Identifier: Apache-2.0
// Compile probe: CGFloat.isNaN, var isNaN: Bool { get }.
import Foundation
import ProbeKit

func probe_Foundation_CGFloat_compile_isNaN(_ r: Recorder) {
    let k: KeyPath<CGFloat, Bool> = \CGFloat.isNaN
    r.record("writable", k is WritableKeyPath<CGFloat, Bool>)
}
