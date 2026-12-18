// SPDX-License-Identifier: Apache-2.0
// Compile probe: CGColorSpaceModel.indexed.
import CoreGraphics
import Foundation
import ProbeKit

func probe_CoreGraphics_CGColor_compile_CGColorSpaceModel_indexed(_ r: Recorder) {
    let _: CGColorSpaceModel = .indexed
    r.record("compiled", true)
}
