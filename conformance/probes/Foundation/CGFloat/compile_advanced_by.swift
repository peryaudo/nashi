// SPDX-License-Identifier: Apache-2.0
// Compile probe: CGFloat.advanced(by:), func advanced(by amount: CGFloat) -> CGFloat.
import Foundation
import ProbeKit

func probe_Foundation_CGFloat_compile_advanced_by(_ r: Recorder) {
    let f: (CGFloat) -> (CGFloat) -> CGFloat = CGFloat.advanced(by:)
    _ = f
    r.record("compiles", true)
}
