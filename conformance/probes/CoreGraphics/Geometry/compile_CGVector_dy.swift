// SPDX-License-Identifier: Apache-2.0
import CoreGraphics
import Foundation
import ProbeKit

func probe_CoreGraphics_Geometry_compile_CGVector_dy(_ r: Recorder) {
    let _: (CGVector) -> CGFloat = { $0.dy }
    let _: WritableKeyPath<CGVector, CGFloat> = \CGVector.dy
    r.record("compiled", true)
}
