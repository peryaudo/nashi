// SPDX-License-Identifier: Apache-2.0
// U1: identifiers of region names.
import Foundation
import ProbeKit

func probe_Foundation_TimeZone_init_identifier_region_names(_ r: Recorder) {
    for input in ["America/New_York", "Asia/Tokyo", "America/Argentina/Buenos_Aires"] {
        let key = input.isEmpty ? "empty" : input
        r.record(key, TimeZone(identifier: input)?.identifier)
    }
}
