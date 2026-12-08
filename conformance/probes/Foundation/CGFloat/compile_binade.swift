// SPDX-License-Identifier: Apache-2.0
// Compile probe: CGFloat.binade, var binade: CGFloat { get }.
import Foundation
import ProbeKit

func probe_Foundation_CGFloat_compile_binade(_ r: Recorder) {
    let k: KeyPath<CGFloat, CGFloat> = \CGFloat.binade
    r.record("writable", k is WritableKeyPath<CGFloat, CGFloat>)
}
