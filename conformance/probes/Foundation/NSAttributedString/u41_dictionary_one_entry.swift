// SPDX-License-Identifier: Apache-2.0
// U41: a dictionary keyed by Key("k") and Key(rawValue: "k"): its count.
import Foundation
import ProbeKit

func probe_Foundation_NSAttributedString_u41_dictionary_one_entry(_ r: Recorder) {
    var d: [NSAttributedString.Key: Int] = [:]
    d[NSAttributedString.Key("k")] = 1
    d[NSAttributedString.Key(rawValue: "k")] = 2
    r.record("count", d.count)
}
