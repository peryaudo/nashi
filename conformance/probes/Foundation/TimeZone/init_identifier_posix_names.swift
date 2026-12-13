// SPDX-License-Identifier: Apache-2.0
// U1: POSIX style names.
import Foundation
import ProbeKit

func probe_Foundation_TimeZone_init_identifier_posix_names(_ r: Recorder) {
    for input in ["EST", "EST5EDT", "CST6CDT"] {
        let key = input.isEmpty ? "empty" : input
        r.record(key, TimeZone(identifier: input)?.identifier)
    }
}
