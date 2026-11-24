// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_URL_init_string_ipv4(_ r: Recorder) {
    let u = URL(string: "http://192.168.0.1:80/")
    r.record("isNil", u == nil)
    r.record("absoluteString", u?.absoluteString)
}
