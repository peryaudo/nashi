// SPDX-License-Identifier: Apache-2.0
import CoreGraphics
import Foundation
import ProbeKit

func probe_CoreGraphics_Geometry_compile_CGVector_init_from(_ r: Recorder) {
    let _: (any Decoder) throws -> CGVector = CGVector.init(from:)
    r.record("compiled", true)
}
