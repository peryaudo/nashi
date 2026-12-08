// SPDX-License-Identifier: Apache-2.0
// Compile probe: CGFloat.nextUp, var nextUp: CGFloat { get }.
import Foundation
import ProbeKit

func probe_Foundation_CGFloat_compile_nextUp(_ r: Recorder) {
    let k: KeyPath<CGFloat, CGFloat> = \CGFloat.nextUp
    r.record("writable", k is WritableKeyPath<CGFloat, CGFloat>)
}
