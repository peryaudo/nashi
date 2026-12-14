// SPDX-License-Identifier: Apache-2.0
// T11: description(withLocale: en_US_POSIX) of a dictionary with NSNumber keys [3, 1, 2]: the exact string.
import Foundation
import ProbeKit

/// An NSNumber of an integer.
private func num(_ v: Int) -> NSNumber { NSNumber(value: v) }

/// An NSString of a Swift string.
private func str(_ s: String) -> NSString { NSString(string: s) }

func probe_Foundation_NSDictionary_t11_locale_posix(_ r: Recorder) {
    let keys: [Int] = [3, 1, 2]
    let values: [String] = ["v3", "v1", "v2"]
    let d = NSDictionary(objects: values.map { str($0) }, forKeys: keys.map { num($0) })
    r.record("text", d.description(withLocale: Locale(identifier: "en_US_POSIX")))
}
