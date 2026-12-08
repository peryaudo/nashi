// SPDX-License-Identifier: Apache-2.0
// Compile probe: CGFloat.init(sign:exponentBitPattern:significandBitPattern:), init(sign: FloatingPointSign, exponentBitPattern: UInt, significandBitPattern: UInt64).
import Foundation
import ProbeKit

func probe_Foundation_CGFloat_compile_init_sign_exponentBitPattern_significandBitPattern(_ r: Recorder) {
    let f: (FloatingPointSign, UInt, UInt64) -> CGFloat = CGFloat.init(sign:exponentBitPattern:significandBitPattern:)
    _ = f
    r.record("compiles", true)
}
