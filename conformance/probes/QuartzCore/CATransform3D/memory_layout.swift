// SPDX-License-Identifier: Apache-2.0
import QuartzCore
import ProbeKit

func probe_QuartzCore_CATransform3D_memory_layout(_ r: Recorder) {
    r.record("size", MemoryLayout<CATransform3D>.size)
    r.record("stride", MemoryLayout<CATransform3D>.stride)
    r.record("alignment", MemoryLayout<CATransform3D>.alignment)
}
