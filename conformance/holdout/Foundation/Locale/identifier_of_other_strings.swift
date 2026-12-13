// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_Locale_identifier_of_other_strings(_ r: Recorder) {
    let inputs: [String] = ["en_GB", "EN-gb", "fr@calendar=buddhist", "de-u-co-phonebk", "zh_Hans_CN", "he_IL", "in_ID", "sr-Cyrl-RS", "und", "x"]
    for s in inputs {
        r.record("i:" + s, Locale(identifier: s).identifier)
    }
}
