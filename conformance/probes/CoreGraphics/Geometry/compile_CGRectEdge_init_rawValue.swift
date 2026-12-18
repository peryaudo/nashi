// SPDX-License-Identifier: Apache-2.0
import CoreGraphics
import Foundation
import ProbeKit

func probe_CoreGraphics_Geometry_compile_CGRectEdge_init_rawValue(_ r: Recorder) {
    let _: (UInt32) -> CGRectEdge? = CGRectEdge.init(rawValue:)
    r.record("compiled", true)
}
