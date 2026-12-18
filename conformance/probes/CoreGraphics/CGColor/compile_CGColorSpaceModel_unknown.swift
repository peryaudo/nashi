// SPDX-License-Identifier: Apache-2.0
// Compile probe: CGColorSpaceModel.unknown.
import CoreGraphics
import Foundation
import ProbeKit

func probe_CoreGraphics_CGColor_compile_CGColorSpaceModel_unknown(_ r: Recorder) {
    let _: CGColorSpaceModel = .unknown
    r.record("compiled", true)
}
