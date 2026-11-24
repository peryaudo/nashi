// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_URL_init_string_ipv6_zone(_ r: Recorder) {
    let u = URL(string: "http://[fe80::1%25en0]/")
    r.record("isNil", u == nil)
    r.record("absoluteString", u?.absoluteString)
}
