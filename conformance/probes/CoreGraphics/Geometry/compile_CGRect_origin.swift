// SPDX-License-Identifier: Apache-2.0
import CoreGraphics
import Foundation
import ProbeKit

func probe_CoreGraphics_Geometry_compile_CGRect_origin(_ r: Recorder) {
    let _: (CGRect) -> CGPoint = { $0.origin }
    let _: WritableKeyPath<CGRect, CGPoint> = \CGRect.origin
    r.record("compiled", true)
}
