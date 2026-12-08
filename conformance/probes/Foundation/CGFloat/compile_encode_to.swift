// SPDX-License-Identifier: Apache-2.0
// Compile probe: CGFloat.encode(to:), func encode(to encoder: any Encoder) throws.
import Foundation
import ProbeKit

func probe_Foundation_CGFloat_compile_encode_to(_ r: Recorder) {
    let f: (CGFloat) -> (any Encoder) throws -> Void = CGFloat.encode(to:)
    _ = f
    r.record("compiles", true)
}
