// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_URL_init_string_two_at_signs(_ r: Recorder) {
    let u = URL(string: "http://a@b@example.com/")
    r.record("isNil", u == nil)
    r.record("absoluteString", u?.absoluteString)
}
