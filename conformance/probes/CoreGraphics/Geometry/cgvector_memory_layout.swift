// SPDX-License-Identifier: Apache-2.0
import CoreGraphics
import Foundation
import ProbeKit

func probe_CoreGraphics_Geometry_cgvector_memory_layout(_ r: Recorder) {
    r.record("layout", [MemoryLayout<CGVector>.size, MemoryLayout<CGVector>.stride, MemoryLayout<CGVector>.alignment])
}
