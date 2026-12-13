// SPDX-License-Identifier: Apache-2.0
// U1: empty, padded, and unknown names.
import Foundation
import ProbeKit

func probe_Foundation_TimeZone_init_identifier_unknown_names(_ r: Recorder) {
    for input in ["", " Asia/Tokyo", "Asia/Tokyo ", "Mars/Olympus"] {
        let key = input.isEmpty ? "empty" : input
        r.record(key, TimeZone(identifier: input)?.identifier)
    }
}
