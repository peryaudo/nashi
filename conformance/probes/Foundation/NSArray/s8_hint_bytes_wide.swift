// SPDX-License-Identifier: Apache-2.0
// S8: sortedArrayHint of one object whose hash is 0x123456789 (whether the hash is cut to 32 bits): the bytes of the Data.
import Foundation
import ProbeKit

/// An object of the probe's own whose hash is a fixed value.
private final class H: NSObject {
    let h: Int
    init(_ h: Int) { self.h = h }
    override var hash: Int { h }
}

/// The bytes of a Data.
private func bytes(_ d: Data) -> [Int] { d.map { Int($0) } }

func probe_Foundation_NSArray_s8_hint_bytes_wide(_ r: Recorder) {
    let a = NSArray(array: [H(0x1_2345_6789)])
    r.record("bytes", bytes(a.sortedArrayHint))
}
