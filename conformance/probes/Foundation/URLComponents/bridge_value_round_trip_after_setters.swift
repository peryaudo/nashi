// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_URLComponents_bridge_value_round_trip_after_setters(_ r: Recorder) {
    var c = URLComponents()
    c.scheme = "http"
    c.host = "h"
    c.port = 70000
    c.path = "/a b"
    c.queryItems = [URLQueryItem(name: "k", value: nil), URLQueryItem(name: "x", value: "y&z")]
    let back = (c as NSURLComponents) as URLComponents
    r.record("string", back.string)
    r.record("port", back.port)
    r.record("queryItemCount", back.queryItems?.count)
    r.record("firstValueIsNil", back.queryItems?.first?.value == nil)
    r.record("equal", back == c)
}
