// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_String_percent_add_no_normalization(_ r: Recorder) {
    r.record("decomposed", "e\u{301}".addingPercentEncoding(withAllowedCharacters: CharacterSet()))
    r.record("precomposed", "\u{E9}".addingPercentEncoding(withAllowedCharacters: CharacterSet()))
}
