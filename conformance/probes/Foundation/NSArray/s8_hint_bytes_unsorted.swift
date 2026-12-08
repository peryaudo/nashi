// SPDX-License-Identifier: Apache-2.0
// S8: sortedArrayHint of objects whose hash is 30, 10, 20 (array order or sorted order): the bytes of the Data.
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

func probe_Foundation_NSArray_s8_hint_bytes_unsorted(_ r: Recorder) {
    let a = NSArray(array: [H(30), H(10), H(20)])
    r.record("bytes", bytes(a.sortedArrayHint))
}
