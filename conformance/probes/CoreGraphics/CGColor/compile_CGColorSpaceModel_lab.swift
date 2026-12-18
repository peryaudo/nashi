// SPDX-License-Identifier: Apache-2.0
// Compile probe: CGColorSpaceModel.lab.
import CoreGraphics
import Foundation
import ProbeKit

func probe_CoreGraphics_CGColor_compile_CGColorSpaceModel_lab(_ r: Recorder) {
    let _: CGColorSpaceModel = .lab
    r.record("compiled", true)
}
