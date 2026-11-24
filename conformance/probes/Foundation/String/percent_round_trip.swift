// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_String_percent_round_trip(_ r: Recorder) {
    let original = "q=\u{E9}t\u{E9} & 100% \u{1F600}"
    let encoded = original.addingPercentEncoding(withAllowedCharacters: .alphanumerics)
    r.record("encoded", encoded)
    r.record("restored", encoded?.removingPercentEncoding == original)
}
