// SPDX-License-Identifier: Apache-2.0
// T11: description(withLocale: nil, indent: 1) with other NSNumber keys: the exact string.
import Foundation
import ProbeKit

/// An NSNumber of an integer.
private func num(_ v: Int) -> NSNumber { NSNumber(value: v) }

/// An NSString of a Swift string.
private func str(_ s: String) -> NSString { NSString(string: s) }

func probe_Foundation_NSDictionary_t11_indent_1_other(_ r: Recorder) {
    let keys: [Int] = [20, 100, 3]
    let values: [String] = ["p", "q", "s"]
    let d = NSDictionary(objects: values.map { str($0) }, forKeys: keys.map { num($0) })
    r.record("text", d.description(withLocale: nil, indent: 1))
}
