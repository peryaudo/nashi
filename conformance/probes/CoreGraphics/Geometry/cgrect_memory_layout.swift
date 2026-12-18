// SPDX-License-Identifier: Apache-2.0
import CoreGraphics
import Foundation
import ProbeKit

func probe_CoreGraphics_Geometry_cgrect_memory_layout(_ r: Recorder) {
    r.record("layout", [MemoryLayout<CGRect>.size, MemoryLayout<CGRect>.stride, MemoryLayout<CGRect>.alignment])
}
