// SPDX-License-Identifier: Apache-2.0
import CoreGraphics
import Foundation
import ProbeKit

func probe_CoreGraphics_Geometry_compile_type_CGVector(_ r: Recorder) {
    let _: CGVector.Type = CGVector.self
    r.record("compiled", true)
}
