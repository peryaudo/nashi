// SPDX-License-Identifier: Apache-2.0
// Compile probe: CGColorSpaceModel.XYZ.
import CoreGraphics
import Foundation
import ProbeKit

func probe_CoreGraphics_CGColor_compile_CGColorSpaceModel_XYZ(_ r: Recorder) {
    let _: CGColorSpaceModel = .XYZ
    r.record("compiled", true)
}
