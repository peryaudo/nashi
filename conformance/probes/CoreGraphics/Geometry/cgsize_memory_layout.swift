// SPDX-License-Identifier: Apache-2.0
import CoreGraphics
import Foundation
import ProbeKit

func probe_CoreGraphics_Geometry_cgsize_memory_layout(_ r: Recorder) {
    r.record("layout", [MemoryLayout<CGSize>.size, MemoryLayout<CGSize>.stride, MemoryLayout<CGSize>.alignment])
}
