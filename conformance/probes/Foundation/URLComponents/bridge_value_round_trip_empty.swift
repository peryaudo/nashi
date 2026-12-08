// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_URLComponents_bridge_value_round_trip_empty(_ r: Recorder) {
    let c = URLComponents()
    let back = (c as NSURLComponents) as URLComponents
    r.record("string", back.string)
    r.record("scheme", back.scheme)
    r.record("host", back.host)
    r.record("path", back.path)
    r.record("query", back.query)
    r.record("equal", back == c)
}
