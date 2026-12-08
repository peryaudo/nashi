// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_URLComponents_URLQueryItem_bridge_round_trip_empty_strings(_ r: Recorder) {
    let item = URLQueryItem(name: "", value: "")
    let back = (item as NSURLQueryItem) as URLQueryItem
    r.record("name", back.name)
    r.record("value", back.value)
    r.record("equal", back == item)
}
