// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_URL_init_string_port_beyond_16_bits(_ r: Recorder) {
    let u = URL(string: "http://example.com:65536/")
    r.record("isNil", u == nil)
    r.record("absoluteString", u?.absoluteString)
}
