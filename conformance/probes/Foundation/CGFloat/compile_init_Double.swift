// SPDX-License-Identifier: Apache-2.0
// Compile probe: CGFloat.init(_:), init(_ value: Double).
import Foundation
import ProbeKit

func probe_Foundation_CGFloat_compile_init_Double(_ r: Recorder) {
    let f: (Double) -> CGFloat = CGFloat.init(_:)
    _ = f
    r.record("compiles", true)
}
