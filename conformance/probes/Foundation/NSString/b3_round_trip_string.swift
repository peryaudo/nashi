// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_NSString_b3_round_trip_string(_ r: Recorder) {
    let s = "h\u{E9}llo \u{1F600}"
    r.record("equal", ((s as NSString) as String) == s)
}
