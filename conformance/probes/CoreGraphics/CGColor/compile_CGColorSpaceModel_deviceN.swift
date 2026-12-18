// SPDX-License-Identifier: Apache-2.0
// Compile probe: CGColorSpaceModel.deviceN.
import CoreGraphics
import Foundation
import ProbeKit

func probe_CoreGraphics_CGColor_compile_CGColorSpaceModel_deviceN(_ r: Recorder) {
    let _: CGColorSpaceModel = .deviceN
    r.record("compiled", true)
}
