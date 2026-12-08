// SPDX-License-Identifier: Apache-2.0
// Compile probe: CGFloat.init(sign:exponent:significand:), init(sign: FloatingPointSign, exponent: Int, significand: CGFloat).
import Foundation
import ProbeKit

func probe_Foundation_CGFloat_compile_init_sign_exponent_significand(_ r: Recorder) {
    let f: (FloatingPointSign, Int, CGFloat) -> CGFloat = CGFloat.init(sign:exponent:significand:)
    _ = f
    r.record("compiles", true)
}
