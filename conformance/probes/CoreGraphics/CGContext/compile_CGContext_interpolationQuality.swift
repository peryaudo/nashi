// SPDX-License-Identifier: Apache-2.0
import CoreGraphics
import CoreFoundation
import Foundation
import ProbeKit

func probe_CoreGraphics_CGContext_compile_CGContext_interpolationQuality(_ r: Recorder) {
    let _: ReferenceWritableKeyPath<CGContext, CGInterpolationQuality> = \CGContext.interpolationQuality
    r.record("compiles", true)
}
