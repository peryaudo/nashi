// SPDX-License-Identifier: Apache-2.0
// T2: componentsJoined(by: "|") with elements that are not strings: described box.
import Foundation
import ProbeKit

/// A string element as a Swift string, or nil when it is not one.
private func text(_ x: Any?) -> String? { x as? String }

/// The UTF-16 code units of a string.
private func units(_ s: String) -> [Int] { s.utf16.map { Int($0) } }

/// An object of the probe's own whose description is a fixed text.
private final class Described: NSObject {
    override var description: String { "BOX" }
}

func probe_Foundation_NSArray_t2_join_described_box(_ r: Recorder) {
    let s = NSArray(array: ["a", Described()]).componentsJoined(by: "|")
    r.record("text", s)
    r.record("units", units(s))
}
