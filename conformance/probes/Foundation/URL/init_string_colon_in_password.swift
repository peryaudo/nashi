// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_URL_init_string_colon_in_password(_ r: Recorder) {
    let u = URL(string: "http://u:p:q@example.com/")
    r.record("isNil", u == nil)
    r.record("absoluteString", u?.absoluteString)
}
