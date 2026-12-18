// SPDX-License-Identifier: Apache-2.0
// Compile probe: CGColorSpaceModel.pattern.
import CoreGraphics
import Foundation
import ProbeKit

func probe_CoreGraphics_CGColor_compile_CGColorSpaceModel_pattern(_ r: Recorder) {
    let _: CGColorSpaceModel = .pattern
    r.record("compiled", true)
}
