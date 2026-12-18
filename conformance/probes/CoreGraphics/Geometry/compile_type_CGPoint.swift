// SPDX-License-Identifier: Apache-2.0
import CoreGraphics
import Foundation
import ProbeKit

func probe_CoreGraphics_Geometry_compile_type_CGPoint(_ r: Recorder) {
    let _: CGPoint.Type = CGPoint.self
    r.record("compiled", true)
}
