// SPDX-License-Identifier: Apache-2.0
// Compile probe: CGFloat.significandBitPattern, var significandBitPattern: UInt64 { get }.
import Foundation
import ProbeKit

func probe_Foundation_CGFloat_compile_significandBitPattern(_ r: Recorder) {
    let k: KeyPath<CGFloat, UInt64> = \CGFloat.significandBitPattern
    r.record("writable", k is WritableKeyPath<CGFloat, UInt64>)
}
