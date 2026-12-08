// SPDX-License-Identifier: Apache-2.0
// Compile probe: CGFloat.distance(to:), func distance(to other: CGFloat) -> CGFloat.
import Foundation
import ProbeKit

func probe_Foundation_CGFloat_compile_distance_to(_ r: Recorder) {
    let f: (CGFloat) -> (CGFloat) -> CGFloat = CGFloat.distance(to:)
    _ = f
    r.record("compiles", true)
}
