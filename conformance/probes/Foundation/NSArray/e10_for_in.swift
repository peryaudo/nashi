// SPDX-License-Identifier: Apache-2.0
// E10: for x in a on a, b, c: the texts collected.
import Foundation
import ProbeKit

/// An NSArray made with init(array:) from Swift strings.
private func strs(_ s: [String]) -> NSArray { NSArray(array: s) }

/// The elements of an NSArray in its order, each as a Swift string or nil.
private func texts(_ a: NSArray) -> [String?] { (0..<a.count).map { a.object(at: $0) as? String } }

func probe_Foundation_NSArray_e10_for_in(_ r: Recorder) {
    var seen: [String?] = []
    for x in strs(["a", "b", "c"]) { seen.append(x as? String) }
    r.record("texts", seen)
}
