// SPDX-License-Identifier: Apache-2.0
// Compile probe: CGFloat.isSubnormal, var isSubnormal: Bool { get }.
import Foundation
import ProbeKit

func probe_Foundation_CGFloat_compile_isSubnormal(_ r: Recorder) {
    let k: KeyPath<CGFloat, Bool> = \CGFloat.isSubnormal
    r.record("writable", k is WritableKeyPath<CGFloat, Bool>)
}
