// SPDX-License-Identifier: Apache-2.0
import CoreGraphics
import Foundation
import ProbeKit

func probe_CoreGraphics_Geometry_compile_CGPoint_y(_ r: Recorder) {
    let _: (CGPoint) -> CGFloat = { $0.y }
    let _: WritableKeyPath<CGPoint, CGFloat> = \CGPoint.y
    r.record("compiled", true)
}
