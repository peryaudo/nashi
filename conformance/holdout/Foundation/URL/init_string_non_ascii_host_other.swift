// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_URL_init_string_non_ascii_host_other(_ r: Recorder) {
    let u = URL(string: "http://caf\u{E9}.example/x")
    r.record("isNil", u == nil)
    r.record("absoluteString", u?.absoluteString)
}
