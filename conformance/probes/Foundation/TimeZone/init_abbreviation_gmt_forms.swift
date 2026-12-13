// SPDX-License-Identifier: Apache-2.0
// U4: GMT forms as abbreviations.
import Foundation
import ProbeKit

func probe_Foundation_TimeZone_init_abbreviation_gmt_forms(_ r: Recorder) {
    for input in ["GMT+9", "UTC+0530", "GMT", "UTC"] {
        let key = input.isEmpty ? "empty" : input
        r.record(key, TimeZone(abbreviation: input)?.identifier)
    }
}
