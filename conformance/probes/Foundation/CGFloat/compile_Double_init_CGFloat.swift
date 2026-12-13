// SPDX-License-Identifier: Apache-2.0
// Compile probe: Double.init(_:), init(_ value: CGFloat).
import Foundation
import ProbeKit

func probe_Foundation_CGFloat_compile_Double_init_CGFloat(_ r: Recorder) {
    let f: (CGFloat) -> Double = Double.init(_:)
    _ = f
    r.record("compiles", true)
}
