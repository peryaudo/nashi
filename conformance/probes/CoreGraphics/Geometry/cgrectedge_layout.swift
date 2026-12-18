// SPDX-License-Identifier: Apache-2.0
import CoreGraphics
import Foundation
import ProbeKit

func probe_CoreGraphics_Geometry_cgrectedge_layout(_ r: Recorder) {
    r.record("layout", [MemoryLayout<CGRectEdge>.size, MemoryLayout<CGRectEdge>.stride, MemoryLayout<CGRectEdge>.alignment])
    r.record("names", [String(reflecting: CGRectEdge.self), String(reflecting: [CGRectEdge].self)])
}
