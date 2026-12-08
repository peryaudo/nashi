// SPDX-License-Identifier: Apache-2.0
// Compile probe: CGFloat.isInfinite, var isInfinite: Bool { get }.
import Foundation
import ProbeKit

func probe_Foundation_CGFloat_compile_isInfinite(_ r: Recorder) {
    let k: KeyPath<CGFloat, Bool> = \CGFloat.isInfinite
    r.record("writable", k is WritableKeyPath<CGFloat, Bool>)
}
