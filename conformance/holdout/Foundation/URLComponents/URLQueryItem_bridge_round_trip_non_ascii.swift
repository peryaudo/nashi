// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_URLComponents_URLQueryItem_bridge_round_trip_non_ascii(_ r: Recorder) {
    let item = URLQueryItem(name: "é", value: "日本")
    let back = (item as NSURLQueryItem) as URLQueryItem
    r.record("name", back.name)
    r.record("value", back.value)
    r.record("equal", back == item)
}
