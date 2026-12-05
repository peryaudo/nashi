// SPDX-License-Identifier: Apache-2.0
// S14: sort(using: #selector(NSString.caseInsensitiveCompare(_:))) on Q, p, P, q, o: the contents.
import Foundation
import ProbeKit

/// An NSMutableArray made with init(array:) from Swift strings.
private func mstrs(_ s: [String]) -> NSMutableArray { NSMutableArray(array: s) }

/// The elements of an NSArray in its order, each as a Swift string or nil.
private func texts(_ a: NSArray) -> [String?] { (0..<a.count).map { a.object(at: $0) as? String } }

func probe_Foundation_NSArray_s14_sort_selector_case_insensitive_other(_ r: Recorder) {
    let m = mstrs(["Q", "p", "P", "q", "o"])
    m.sort(using: #selector(NSString.caseInsensitiveCompare(_:)))
    r.record("contents", texts(m))
}
