// SPDX-License-Identifier: Apache-2.0
// T1: description of a set whose one member is Described(): text and code units.
import Foundation
import ProbeKit

/// The UTF-16 code units of a text.
private func units(_ s: String) -> [Int] { s.utf16.map { Int($0) } }

/// A member whose description is a fixed text.
private final class Described: NSObject {
    override var description: String { "BOX" }
}

func probe_Foundation_NSSet_t1_description_described_box(_ r: Recorder) {
    let d = NSSet(array: [Described()]).description
    r.record("text", d)
    r.record("units", units(d))
}
