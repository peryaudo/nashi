// SPDX-License-Identifier: Apache-2.0
// Compile probe: CGFloat.init(from:), init(from decoder: any Decoder) throws.
import Foundation
import ProbeKit

func probe_Foundation_CGFloat_compile_init_from(_ r: Recorder) {
    let f: (any Decoder) throws -> CGFloat = CGFloat.init(from:)
    _ = f
    r.record("compiles", true)
}
