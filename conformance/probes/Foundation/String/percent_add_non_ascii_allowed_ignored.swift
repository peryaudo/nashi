// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_String_percent_add_non_ascii_allowed_ignored(_ r: Recorder) {
    let allowed = CharacterSet(charactersIn: "abc\u{E9}\u{1F600}")
    r.record("value", "abcd\u{E9}\u{1F600}".addingPercentEncoding(withAllowedCharacters: allowed))
}
