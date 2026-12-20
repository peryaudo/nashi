// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_String_localizedStandardContains_case_match(_ r: Recorder) {
    let text = "alpha-beta-gamma"
    r.record("contains", text.localizedStandardContains("BETA"))
}
