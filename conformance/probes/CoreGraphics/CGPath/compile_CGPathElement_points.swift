// SPDX-License-Identifier: Apache-2.0
import CoreGraphics
import Foundation
import ProbeKit

func probe_CoreGraphics_CGPath_compile_CGPathElement_points(_ r: Recorder) {
    let _: WritableKeyPath<CGPathElement, UnsafeMutablePointer<CGPoint>> = \CGPathElement.points
    r.record("compiled", true)
}
