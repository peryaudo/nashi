// SPDX-License-Identifier: Apache-2.0
// U41: the behavior of the public probe u41_dictionary_one_entry, with other inputs.
import Foundation
import ProbeKit

func probe_Foundation_NSAttributedString_u41_dictionary_one_entry_other(_ r: Recorder) {
    var d: [NSAttributedString.Key: Int] = [:]
    d[NSAttributedString.Key("zz")] = 5
    d[NSAttributedString.Key(rawValue: "zz")] = 6
    d[NSAttributedString.Key("y")] = 7
    r.record("count", d.count)
}
