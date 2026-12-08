// SPDX-License-Identifier: Apache-2.0
// Compile probe: CGFloat.hashValue, var hashValue: Int { get }.
import Foundation
import ProbeKit

func probe_Foundation_CGFloat_compile_hashValue(_ r: Recorder) {
    let k: KeyPath<CGFloat, Int> = \CGFloat.hashValue
    r.record("writable", k is WritableKeyPath<CGFloat, Int>)
}
