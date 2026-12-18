// SPDX-License-Identifier: Apache-2.0
import CoreGraphics
import Foundation
import ProbeKit

func probe_CoreGraphics_Geometry_compile_CGVector_zero(_ r: Recorder) {
    let _: () -> CGVector = { CGVector.zero }
    r.record("compiled", true)
}
