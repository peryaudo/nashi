// SPDX-License-Identifier: Apache-2.0
import CoreGraphics
import Foundation
import ProbeKit

func probe_CoreGraphics_Geometry_compile_CGRectEdge_rawValue(_ r: Recorder) {
    let _: (CGRectEdge) -> UInt32 = { $0.rawValue }
    r.record("compiled", true)
}
