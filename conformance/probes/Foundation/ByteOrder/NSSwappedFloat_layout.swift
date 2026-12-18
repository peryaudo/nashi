// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_ByteOrder_NSSwappedFloat_layout(_ r: Recorder) {
    r.record("size", MemoryLayout<NSSwappedFloat>.size)
    r.record("stride", MemoryLayout<NSSwappedFloat>.stride)
    r.record("alignment", MemoryLayout<NSSwappedFloat>.alignment)
}
