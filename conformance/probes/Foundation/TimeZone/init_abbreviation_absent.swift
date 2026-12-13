// SPDX-License-Identifier: Apache-2.0
// U4: keys that are not in the dictionary.
import Foundation
import ProbeKit

func probe_Foundation_TimeZone_init_abbreviation_absent(_ r: Recorder) {
    for input in ["gmt", "pst", "ZZZ", ""] {
        let key = input.isEmpty ? "empty" : input
        r.record(key, TimeZone(abbreviation: input)?.identifier)
    }
}
