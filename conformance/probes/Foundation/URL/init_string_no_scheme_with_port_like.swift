// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_URL_init_string_no_scheme_with_port_like(_ r: Recorder) {
    let u = URL(string: "example.com:8080/path")
    r.record("isNil", u == nil)
    r.record("absoluteString", u?.absoluteString)
}
