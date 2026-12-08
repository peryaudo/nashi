// SPDX-License-Identifier: Apache-2.0
// Compile probe: CGFloat.exponentBitPattern, var exponentBitPattern: UInt { get }.
import Foundation
import ProbeKit

func probe_Foundation_CGFloat_compile_exponentBitPattern(_ r: Recorder) {
    let k: KeyPath<CGFloat, UInt> = \CGFloat.exponentBitPattern
    r.record("writable", k is WritableKeyPath<CGFloat, UInt>)
}
