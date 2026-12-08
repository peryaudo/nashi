// SPDX-License-Identifier: Apache-2.0
// Compile probe: CGFloat.init(integerLiteral:), init(integerLiteral value: Int).
import Foundation
import ProbeKit

func probe_Foundation_CGFloat_compile_init_integerLiteral(_ r: Recorder) {
    let f: (Int) -> CGFloat = CGFloat.init(integerLiteral:)
    _ = f
    r.record("compiles", true)
}
