// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_URL_init_string_space_in_query(_ r: Recorder) {
    let u = URL(string: "http://example.com/?q=a b&c=d e")
    r.record("isNil", u == nil)
    r.record("absoluteString", u?.absoluteString)
}
