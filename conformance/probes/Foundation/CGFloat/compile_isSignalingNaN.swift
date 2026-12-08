// SPDX-License-Identifier: Apache-2.0
// Compile probe: CGFloat.isSignalingNaN, var isSignalingNaN: Bool { get }.
import Foundation
import ProbeKit

func probe_Foundation_CGFloat_compile_isSignalingNaN(_ r: Recorder) {
    let k: KeyPath<CGFloat, Bool> = \CGFloat.isSignalingNaN
    r.record("writable", k is WritableKeyPath<CGFloat, Bool>)
}
