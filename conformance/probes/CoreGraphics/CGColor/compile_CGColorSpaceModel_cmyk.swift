// SPDX-License-Identifier: Apache-2.0
// Compile probe: CGColorSpaceModel.cmyk.
import CoreGraphics
import Foundation
import ProbeKit

func probe_CoreGraphics_CGColor_compile_CGColorSpaceModel_cmyk(_ r: Recorder) {
    let _: CGColorSpaceModel = .cmyk
    r.record("compiled", true)
}
