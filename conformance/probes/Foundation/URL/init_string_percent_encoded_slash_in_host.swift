// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_URL_init_string_percent_encoded_slash_in_host(_ r: Recorder) {
    let u = URL(string: "http://a%2Fb.example/")
    r.record("isNil", u == nil)
    r.record("absoluteString", u?.absoluteString)
}
