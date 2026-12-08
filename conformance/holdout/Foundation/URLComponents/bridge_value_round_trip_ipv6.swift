// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_URLComponents_bridge_value_round_trip_ipv6(_ r: Recorder) {
    let c = URLComponents(string: "http://[::1]:80/%C3%A9?k=%26#x")!
    let back = (c as NSURLComponents) as URLComponents
    r.record("string", back.string)
    r.record("host", back.host)
    r.record("equal", back == c)
}
