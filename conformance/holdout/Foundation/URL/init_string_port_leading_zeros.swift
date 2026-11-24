// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_URL_init_string_port_leading_zeros(_ r: Recorder) {
    let u = URL(string: "http://example.com:0080/")
    r.record("isNil", u == nil)
    r.record("absoluteString", u?.absoluteString)
}
