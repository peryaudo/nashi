// SPDX-License-Identifier: Apache-2.0
// Compile probe: CGColorSpaceModel.rawValue.
import CoreGraphics
import Foundation
import ProbeKit

func probe_CoreGraphics_CGColor_compile_CGColorSpaceModel_rawValue(_ r: Recorder) {
    let _: (CGColorSpaceModel) -> Int32 = { $0.rawValue }
    r.record("compiled", true)
}
