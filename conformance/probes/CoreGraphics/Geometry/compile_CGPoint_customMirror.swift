// SPDX-License-Identifier: Apache-2.0
import CoreGraphics
import Foundation
import ProbeKit

func probe_CoreGraphics_Geometry_compile_CGPoint_customMirror(_ r: Recorder) {
    let _: (CGPoint) -> Mirror = { $0.customMirror }
    r.record("compiled", true)
}
