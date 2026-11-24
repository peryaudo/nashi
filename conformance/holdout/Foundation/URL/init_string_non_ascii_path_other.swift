// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_URL_init_string_non_ascii_path_other(_ r: Recorder) {
    let u = URL(string: "http://example.com/\u{65E5}\u{672C}/\u{FC}")
    r.record("isNil", u == nil)
    r.record("absoluteString", u?.absoluteString)
}
