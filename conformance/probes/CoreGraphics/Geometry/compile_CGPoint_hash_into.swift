// SPDX-License-Identifier: Apache-2.0
import CoreGraphics
import Foundation
import ProbeKit

func probe_CoreGraphics_Geometry_compile_CGPoint_hash_into(_ r: Recorder) {
    let _: (CGPoint, inout Hasher) -> Void = { $0.hash(into: &$1) }
    r.record("compiled", true)
}
