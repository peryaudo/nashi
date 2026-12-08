// SPDX-License-Identifier: Apache-2.0
// Compile probe: CGFloat.significandWidth, var significandWidth: Int { get }.
import Foundation
import ProbeKit

func probe_Foundation_CGFloat_compile_significandWidth(_ r: Recorder) {
    let k: KeyPath<CGFloat, Int> = \CGFloat.significandWidth
    r.record("writable", k is WritableKeyPath<CGFloat, Int>)
}
