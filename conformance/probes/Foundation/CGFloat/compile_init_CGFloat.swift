// SPDX-License-Identifier: Apache-2.0
// Compile probe: CGFloat.init(_:), init(_ value: CGFloat).
import Foundation
import ProbeKit

func probe_Foundation_CGFloat_compile_init_CGFloat(_ r: Recorder) {
    let f: (CGFloat) -> CGFloat = CGFloat.init(_:)
    _ = f
    r.record("compiles", true)
}
