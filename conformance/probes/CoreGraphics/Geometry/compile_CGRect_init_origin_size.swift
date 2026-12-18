// SPDX-License-Identifier: Apache-2.0
import CoreGraphics
import Foundation
import ProbeKit

func probe_CoreGraphics_Geometry_compile_CGRect_init_origin_size(_ r: Recorder) {
    let _: (CGPoint, CGSize) -> CGRect = CGRect.init(origin:size:)
    r.record("compiled", true)
}
