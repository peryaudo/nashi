// SPDX-License-Identifier: Apache-2.0
// B10: NSDictionary(dictionary:) given a Swift [String: Int]: the count and isEqual(to:) the source.
import Foundation
import ProbeKit

func probe_Foundation_NSDictionary_b10_init_dictionary_swift(_ r: Recorder) {
    let source: [String: Int] = ["a": 1, "b": 2]
    let d = NSDictionary(dictionary: source)
    r.record("count", d.count)
    r.record("equal", d.isEqual(to: source))
}
