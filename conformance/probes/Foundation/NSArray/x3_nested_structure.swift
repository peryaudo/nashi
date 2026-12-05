// SPDX-License-Identifier: Apache-2.0
// X3: an array holding a dictionary holding an array, against an equal structure built separately.
import Foundation
import ProbeKit

/// An NSArray made with init(array:) from Swift strings.
private func strs(_ s: [String]) -> NSArray { NSArray(array: s) }

func probe_Foundation_NSArray_x3_nested_structure(_ r: Recorder) {
    func make() -> NSArray {
        NSArray(array: [NSDictionary(object: strs(["x", "y"]), forKey: NSString(string: "k"))])
    }
    r.record("equal", make().isEqual(to: make() as! [Any]))
}
