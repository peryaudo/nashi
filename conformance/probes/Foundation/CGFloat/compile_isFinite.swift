// SPDX-License-Identifier: Apache-2.0
// Compile probe: CGFloat.isFinite, var isFinite: Bool { get }.
import Foundation
import ProbeKit

func probe_Foundation_CGFloat_compile_isFinite(_ r: Recorder) {
    let k: KeyPath<CGFloat, Bool> = \CGFloat.isFinite
    r.record("writable", k is WritableKeyPath<CGFloat, Bool>)
}
