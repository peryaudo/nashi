// SPDX-License-Identifier: Apache-2.0
import CoreGraphics
import Foundation
import ProbeKit

func probe_CoreGraphics_Geometry_compile_type_CGRectEdge(_ r: Recorder) {
    let _: CGRectEdge.Type = CGRectEdge.self
    r.record("compiled", true)
}
