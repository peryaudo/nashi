// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_NSString_a36_utf16_units_count_splits_pair(_ r: Recorder) {
    // The pair of U+1F600 with a count of 1: only the high surrogate.
    let buffer: [UInt16] = [0xD83D, 0xDE00]
    let s = buffer.withUnsafeBufferPointer { String(utf16CodeUnits: $0.baseAddress!, count: 1) }
    r.record("units", s.utf16.map { Int($0) })
}
