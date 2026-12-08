// SPDX-License-Identifier: Apache-2.0
// Compile probe: CGFloat.isLess(than:), func isLess(than other: CGFloat) -> Bool.
import Foundation
import ProbeKit

func probe_Foundation_CGFloat_compile_isLess_than(_ r: Recorder) {
    let f: (CGFloat) -> (CGFloat) -> Bool = CGFloat.isLess(than:)
    _ = f
    r.record("compiles", true)
}
