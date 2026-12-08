// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_URLComponents_bridge_value_round_trip(_ r: Recorder) {
    let c = URLComponents(string: "https://u%40x:p%3Aq@example.com:8443/a%20b/c?q=1&r=two%20words#frag%2Fx")!
    let back = (c as NSURLComponents) as URLComponents
    r.record("string", back.string)
    r.record("port", back.port)
    r.record("percentEncodedUser", back.percentEncodedUser)
    r.record("percentEncodedPassword", back.percentEncodedPassword)
    r.record("equal", back == c)
}
