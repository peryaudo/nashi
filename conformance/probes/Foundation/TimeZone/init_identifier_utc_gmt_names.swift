// SPDX-License-Identifier: Apache-2.0
// U1: names of the zero offset zones.
import Foundation
import ProbeKit

func probe_Foundation_TimeZone_init_identifier_utc_gmt_names(_ r: Recorder) {
    for input in ["Etc/UTC", "Etc/GMT+5", "UTC", "GMT", "Z"] {
        let key = input.isEmpty ? "empty" : input
        r.record(key, TimeZone(identifier: input)?.identifier)
    }
}
