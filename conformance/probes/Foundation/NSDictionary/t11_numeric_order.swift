// SPDX-License-Identifier: Apache-2.0
// T11: description(withLocale: nil) with NSNumber keys [10, 9, 100]: tells a numeric order from a text order and from none.
import Foundation
import ProbeKit

/// An NSNumber of an integer.
private func num(_ v: Int) -> NSNumber { NSNumber(value: v) }

/// An NSString of a Swift string.
private func str(_ s: String) -> NSString { NSString(string: s) }

func probe_Foundation_NSDictionary_t11_numeric_order(_ r: Recorder) {
    let keys: [Int] = [10, 9, 100]
    let values: [String] = ["v10", "v9", "v100"]
    let d = NSDictionary(objects: values.map { str($0) }, forKeys: keys.map { num($0) })
    r.record("text", d.description(withLocale: nil))
}
