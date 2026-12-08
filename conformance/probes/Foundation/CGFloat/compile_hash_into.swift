// SPDX-License-Identifier: Apache-2.0
// Compile probe: CGFloat.hash(into:), func hash(into hasher: inout Hasher).
import Foundation
import ProbeKit

func probe_Foundation_CGFloat_compile_hash_into(_ r: Recorder) {
    let f: (CGFloat) -> (inout Hasher) -> Void = CGFloat.hash(into:)
    _ = f
    r.record("compiles", true)
}
