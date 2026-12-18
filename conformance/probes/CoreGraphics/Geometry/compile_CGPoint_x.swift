// SPDX-License-Identifier: Apache-2.0
import CoreGraphics
import Foundation
import ProbeKit

func probe_CoreGraphics_Geometry_compile_CGPoint_x(_ r: Recorder) {
    let _: (CGPoint) -> CGFloat = { $0.x }
    let _: WritableKeyPath<CGPoint, CGFloat> = \CGPoint.x
    r.record("compiled", true)
}
