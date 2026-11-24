// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_URL_init_string_ipv6_other(_ r: Recorder) {
    let u = URL(string: "https://[fe80::a]/")
    r.record("isNil", u == nil)
    r.record("absoluteString", u?.absoluteString)
}
