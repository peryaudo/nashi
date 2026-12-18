// SPDX-License-Identifier: Apache-2.0
import CoreGraphics
import Foundation
import ProbeKit

func probe_CoreGraphics_Geometry_compile_CGPoint_zero(_ r: Recorder) {
    let _: () -> CGPoint = { CGPoint.zero }
    r.record("compiled", true)
}
