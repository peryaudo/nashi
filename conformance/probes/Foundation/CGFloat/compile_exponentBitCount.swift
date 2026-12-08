// SPDX-License-Identifier: Apache-2.0
// Compile probe: CGFloat.exponentBitCount, static var exponentBitCount: Int { get }.
import Foundation
import ProbeKit

func probe_Foundation_CGFloat_compile_exponentBitCount(_ r: Recorder) {
    let v: Int = CGFloat.exponentBitCount
    _ = v
    r.record("compiles", true)
}
