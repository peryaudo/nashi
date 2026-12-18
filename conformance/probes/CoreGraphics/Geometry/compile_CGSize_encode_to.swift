// SPDX-License-Identifier: Apache-2.0
import CoreGraphics
import Foundation
import ProbeKit

func probe_CoreGraphics_Geometry_compile_CGSize_encode_to(_ r: Recorder) {
    let _: (CGSize, any Encoder) throws -> Void = { try $0.encode(to: $1) }
    r.record("compiled", true)
}
