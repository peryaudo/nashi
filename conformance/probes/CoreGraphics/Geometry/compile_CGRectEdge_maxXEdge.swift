// SPDX-License-Identifier: Apache-2.0
import CoreGraphics
import Foundation
import ProbeKit

func probe_CoreGraphics_Geometry_compile_CGRectEdge_maxXEdge(_ r: Recorder) {
    let _: CGRectEdge = .maxXEdge
    r.record("compiled", true)
}
