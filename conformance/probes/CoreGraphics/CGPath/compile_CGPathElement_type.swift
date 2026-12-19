// SPDX-License-Identifier: Apache-2.0
import CoreGraphics
import Foundation
import ProbeKit

func probe_CoreGraphics_CGPath_compile_CGPathElement_type(_ r: Recorder) {
    let _: WritableKeyPath<CGPathElement, CGPathElementType> = \CGPathElement.type
    r.record("compiled", true)
}
