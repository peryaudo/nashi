// SPDX-License-Identifier: Apache-2.0
// B9: a.adding("c") as? [String] on a, b.
import Foundation
import ProbeKit

/// An NSArray made with init(array:) from Swift strings.
private func strs(_ s: [String]) -> NSArray { NSArray(array: s) }

/// The elements of an NSArray in its order, each as a Swift string or nil.
private func texts(_ a: NSArray) -> [String?] { (0..<a.count).map { a.object(at: $0) as? String } }

func probe_Foundation_NSArray_b9_adding_cast(_ r: Recorder) {
    r.record("texts", strs(["a", "b"]).adding("c") as? [String])
}
