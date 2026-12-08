// SPDX-License-Identifier: Apache-2.0
// Compile probe: CGFloat.isNormal, var isNormal: Bool { get }.
import Foundation
import ProbeKit

func probe_Foundation_CGFloat_compile_isNormal(_ r: Recorder) {
    let k: KeyPath<CGFloat, Bool> = \CGFloat.isNormal
    r.record("writable", k is WritableKeyPath<CGFloat, Bool>)
}
