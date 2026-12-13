// SPDX-License-Identifier: Apache-2.0
// U1: whether an alias is kept as given.
import Foundation
import ProbeKit

func probe_Foundation_TimeZone_init_identifier_aliases(_ r: Recorder) {
    for input in ["Asia/Calcutta", "Asia/Kolkata", "US/Eastern", "Europe/Kiev", "Europe/Kyiv", "America/Buenos_Aires"] {
        let key = input.isEmpty ? "empty" : input
        r.record(key, TimeZone(identifier: input)?.identifier)
    }
}
