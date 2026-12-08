// SPDX-License-Identifier: Apache-2.0
// Compile probe: CGFloat.init(nan:signaling:), init(nan payload: CGFloat.RawSignificand, signaling: Bool).
import Foundation
import ProbeKit

func probe_Foundation_CGFloat_compile_init_nan_signaling(_ r: Recorder) {
    let f: (CGFloat.RawSignificand, Bool) -> CGFloat = CGFloat.init(nan:signaling:)
    _ = f
    r.record("compiles", true)
}
