// SPDX-License-Identifier: Apache-2.0
import CoreGraphics
import Foundation
import ProbeKit

func probe_CoreGraphics_Geometry_compile_type_CGRect(_ r: Recorder) {
    let _: CGRect.Type = CGRect.self
    r.record("compiled", true)
}
