// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_DateComponents_timezone_alias_and_unknown_mixed(_ r: Recorder) {
    for name in ["US/Eastern", "America/New_York", "Nowhere", "Europe/London", "europe/london"] {
        let z = NSTimeZone(name: name)
        r.record(name, [z?.name ?? "nil", String(z?.secondsFromGMT(for: Date(timeIntervalSince1970: 1_700_000_000)) ?? -1)])
    }
}
