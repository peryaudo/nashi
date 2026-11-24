// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_URL_init_string_non_ascii_fragment(_ r: Recorder) {
    let u = URL(string: "http://example.com/#\u{E9}")
    r.record("isNil", u == nil)
    r.record("absoluteString", u?.absoluteString)
}
