// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_ByteOrder_NSSwappedDouble_layout(_ r: Recorder) {
    r.record("size", MemoryLayout<NSSwappedDouble>.size)
    r.record("stride", MemoryLayout<NSSwappedDouble>.stride)
    r.record("alignment", MemoryLayout<NSSwappedDouble>.alignment)
}
