// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_String_localizedStandardContains_case_accent(_ r: Recorder) {
    let inputs = ["cafe", "CAFE", "café", "CAFÉ", "tea"]
    r.record("results", inputs.map { $0.localizedStandardContains("cafe") })
}
