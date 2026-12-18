// SPDX-License-Identifier: Apache-2.0
import CoreGraphics
import Foundation
import ProbeKit

func probe_CoreGraphics_Geometry_cgrectedge_memory_layout(_ r: Recorder) {
    r.record("layout", [MemoryLayout<CGRectEdge>.size, MemoryLayout<CGRectEdge>.stride, MemoryLayout<CGRectEdge>.alignment])
}
