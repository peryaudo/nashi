// SPDX-License-Identifier: Apache-2.0
// Compile probe: CGFloat.isEqual(to:), func isEqual(to other: CGFloat) -> Bool.
import Foundation
import ProbeKit

func probe_Foundation_CGFloat_compile_isEqual_to(_ r: Recorder) {
    let f: (CGFloat) -> (CGFloat) -> Bool = CGFloat.isEqual(to:)
    _ = f
    r.record("compiles", true)
}
