// SPDX-License-Identifier: Apache-2.0
// Size, stride and alignment of the struct.
import Foundation
import ProbeKit

func probe_Foundation_CGFloat_type_memory_layout(_ r: Recorder) {
    r.record("size", MemoryLayout<CGFloat>.size)
    r.record("stride", MemoryLayout<CGFloat>.stride)
    r.record("alignment", MemoryLayout<CGFloat>.alignment)
}
