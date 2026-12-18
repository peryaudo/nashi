// SPDX-License-Identifier: Apache-2.0
import CoreGraphics
import Foundation
import ProbeKit

func probe_CoreGraphics_Geometry_compile_CGVector_dx(_ r: Recorder) {
    let _: (CGVector) -> CGFloat = { $0.dx }
    let _: WritableKeyPath<CGVector, CGFloat> = \CGVector.dx
    r.record("compiled", true)
}
