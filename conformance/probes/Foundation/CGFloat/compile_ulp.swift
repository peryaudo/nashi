// SPDX-License-Identifier: Apache-2.0
// Compile probe: CGFloat.ulp, var ulp: CGFloat { get }.
import Foundation
import ProbeKit

func probe_Foundation_CGFloat_compile_ulp(_ r: Recorder) {
    let k: KeyPath<CGFloat, CGFloat> = \CGFloat.ulp
    r.record("writable", k is WritableKeyPath<CGFloat, CGFloat>)
}
