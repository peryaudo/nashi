// SPDX-License-Identifier: Apache-2.0
// Compile probe: CGFloat.significandBitCount, static var significandBitCount: Int { get }.
import Foundation
import ProbeKit

func probe_Foundation_CGFloat_compile_significandBitCount(_ r: Recorder) {
    let v: Int = CGFloat.significandBitCount
    _ = v
    r.record("compiles", true)
}
