// SPDX-License-Identifier: Apache-2.0
// Compile probe: CGFloat.isLessThanOrEqualTo(_:), func isLessThanOrEqualTo(_ other: CGFloat) -> Bool.
import Foundation
import ProbeKit

func probe_Foundation_CGFloat_compile_isLessThanOrEqualTo(_ r: Recorder) {
    let f: (CGFloat) -> (CGFloat) -> Bool = CGFloat.isLessThanOrEqualTo(_:)
    _ = f
    r.record("compiles", true)
}
