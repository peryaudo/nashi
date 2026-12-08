// SPDX-License-Identifier: Apache-2.0
// Compile probe: CGFloat.bitPattern, var bitPattern: UInt.
import Foundation
import ProbeKit

func probe_Foundation_CGFloat_compile_bitPattern(_ r: Recorder) {
    let k: KeyPath<CGFloat, UInt> = \CGFloat.bitPattern
    r.record("writable", k is WritableKeyPath<CGFloat, UInt>)
}
