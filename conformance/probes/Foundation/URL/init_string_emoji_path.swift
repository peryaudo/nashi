// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_URL_init_string_emoji_path(_ r: Recorder) {
    let u = URL(string: "http://example.com/\u{1F600}")
    r.record("isNil", u == nil)
    r.record("absoluteString", u?.absoluteString)
}
