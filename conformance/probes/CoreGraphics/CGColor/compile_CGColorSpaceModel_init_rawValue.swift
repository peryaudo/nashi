// SPDX-License-Identifier: Apache-2.0
// Compile probe: CGColorSpaceModel.init(rawValue:).
import CoreGraphics
import Foundation
import ProbeKit

func probe_CoreGraphics_CGColor_compile_CGColorSpaceModel_init_rawValue(_ r: Recorder) {
    let _: (Int32) -> CGColorSpaceModel? = CGColorSpaceModel.init(rawValue:)
    r.record("compiled", true)
}
