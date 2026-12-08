// SPDX-License-Identifier: Apache-2.0
// Compile probe: CGFloat.isCanonical, var isCanonical: Bool { get }.
import Foundation
import ProbeKit

func probe_Foundation_CGFloat_compile_isCanonical(_ r: Recorder) {
    let k: KeyPath<CGFloat, Bool> = \CGFloat.isCanonical
    r.record("writable", k is WritableKeyPath<CGFloat, Bool>)
}
