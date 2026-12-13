// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_DateComponents_timezone_alias_names(_ r: Recorder) {
    for name in ["US/Pacific", "Japan", "Asia/Calcutta", "Asia/Kolkata", "Etc/UTC", "UTC", "Zulu", "GMT", "Etc/GMT+5"] {
        let z = TimeZone(identifier: name)
        r.record(name, [z?.identifier ?? "nil", String(z?.secondsFromGMT(for: Date(timeIntervalSince1970: 1_700_000_000)) ?? -1)])
    }
}
