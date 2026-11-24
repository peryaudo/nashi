// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_String_percent_add_letters_only_set(_ r: Recorder) {
    r.record("value", "ab-cd\u{F1}".addingPercentEncoding(withAllowedCharacters: .letters))
}
