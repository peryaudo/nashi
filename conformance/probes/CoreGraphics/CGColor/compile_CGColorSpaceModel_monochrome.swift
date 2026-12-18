// SPDX-License-Identifier: Apache-2.0
// Compile probe: CGColorSpaceModel.monochrome.
import CoreGraphics
import Foundation
import ProbeKit

func probe_CoreGraphics_CGColor_compile_CGColorSpaceModel_monochrome(_ r: Recorder) {
    let _: CGColorSpaceModel = .monochrome
    r.record("compiled", true)
}
