// SPDX-License-Identifier: Apache-2.0
import CoreGraphics
import Foundation
import ProbeKit

func probe_CoreGraphics_Geometry_compile_CGPoint_debugDescription(_ r: Recorder) {
    let _: (CGPoint) -> String = { $0.debugDescription }
    r.record("compiled", true)
}
