// SPDX-License-Identifier: Apache-2.0
// Compile probe: CGFloat.isZero, var isZero: Bool { get }.
import Foundation
import ProbeKit

func probe_Foundation_CGFloat_compile_isZero(_ r: Recorder) {
    let k: KeyPath<CGFloat, Bool> = \CGFloat.isZero
    r.record("writable", k is WritableKeyPath<CGFloat, Bool>)
}
