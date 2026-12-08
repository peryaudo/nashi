// SPDX-License-Identifier: Apache-2.0
// Compile probe: CGFloat.init(floatLiteral:), init(floatLiteral value: Double).
import Foundation
import ProbeKit

func probe_Foundation_CGFloat_compile_init_floatLiteral(_ r: Recorder) {
    let f: (Double) -> CGFloat = CGFloat.init(floatLiteral:)
    _ = f
    r.record("compiles", true)
}
