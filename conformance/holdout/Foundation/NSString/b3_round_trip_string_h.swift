// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_NSString_b3_round_trip_string_h(_ r: Recorder) {
    let s = "\u{FC}ber \u{1F680}"
    r.record("equal", ((s as NSString) as String) == s)
}
