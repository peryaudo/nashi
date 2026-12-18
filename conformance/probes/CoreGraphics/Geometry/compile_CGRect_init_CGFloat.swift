// SPDX-License-Identifier: Apache-2.0
import CoreGraphics
import Foundation
import ProbeKit

func probe_CoreGraphics_Geometry_compile_CGRect_init_CGFloat(_ r: Recorder) {
    let _: (CGFloat, CGFloat, CGFloat, CGFloat) -> CGRect = CGRect.init(x:y:width:height:)
    r.record("compiled", true)
}
