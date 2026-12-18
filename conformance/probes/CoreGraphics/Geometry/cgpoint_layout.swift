// SPDX-License-Identifier: Apache-2.0
import CoreGraphics
import Foundation
import ProbeKit

func probe_CoreGraphics_Geometry_cgpoint_layout(_ r: Recorder) {
    r.record("layout", [MemoryLayout<CGPoint>.size, MemoryLayout<CGPoint>.stride, MemoryLayout<CGPoint>.alignment])
    r.record("names", [String(reflecting: CGPoint.self), String(reflecting: [CGPoint].self)])
}
