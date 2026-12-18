// SPDX-License-Identifier: Apache-2.0
// Compile probe: CGColorSpaceModel.
import CoreGraphics
import Foundation
import ProbeKit

func probe_CoreGraphics_CGColor_compile_type_CGColorSpaceModel(_ r: Recorder) {
    let _: CGColorSpaceModel.Type = CGColorSpaceModel.self
    r.record("compiled", true)
}
