// SPDX-License-Identifier: Apache-2.0
// E12: a.reversed() through the Sequence conformance, as texts.
import Foundation
import ProbeKit

/// An NSArray made with init(array:) from Swift strings.
private func strs(_ s: [String]) -> NSArray { NSArray(array: s) }

/// The elements of an NSArray in its order, each as a Swift string or nil.
private func texts(_ a: NSArray) -> [String?] { (0..<a.count).map { a.object(at: $0) as? String } }

func probe_Foundation_NSArray_e12_reversed(_ r: Recorder) {
    r.record("texts", strs(["a", "b", "c"]).reversed().map { $0 as? String })
}
