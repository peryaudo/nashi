// SPDX-License-Identifier: Apache-2.0
import CoreGraphics
import Foundation
import ProbeKit

func probe_CoreGraphics_Geometry_compile_CGVector_init_CGFloat(_ r: Recorder) {
    let _: (CGFloat, CGFloat) -> CGVector = CGVector.init(dx:dy:)
    r.record("compiled", true)
}
