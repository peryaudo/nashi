// SPDX-License-Identifier: Apache-2.0
// Compile probe: CGFloat.significand, var significand: CGFloat { get }.
import Foundation
import ProbeKit

func probe_Foundation_CGFloat_compile_significand(_ r: Recorder) {
    let k: KeyPath<CGFloat, CGFloat> = \CGFloat.significand
    r.record("writable", k is WritableKeyPath<CGFloat, CGFloat>)
}
