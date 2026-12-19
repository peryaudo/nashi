// SPDX-License-Identifier: Apache-2.0
import CoreGraphics
import Foundation
import ProbeKit

func probe_CoreGraphics_CGAffineTransform_compile_CGAffineTransform_hash_into(_ r: Recorder) {
    let _: (CGAffineTransform, inout Hasher) -> Void = { $0.hash(into: &$1) }
    r.record("compiled", true)
}
