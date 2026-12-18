// SPDX-License-Identifier: Apache-2.0
import CoreGraphics
import Foundation
import ProbeKit

func probe_CoreGraphics_Geometry_compile_CGRectEdge_minYEdge(_ r: Recorder) {
    let _: CGRectEdge = .minYEdge
    r.record("compiled", true)
}
