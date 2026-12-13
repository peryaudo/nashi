// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_DateComponents_json_encode_key_order_unsorted(_ r: Recorder) {
    let c = DateComponents(year: 2024, month: 3, day: 10)
    let data = try! JSONEncoder().encode(c)
    let obj = try! JSONSerialization.jsonObject(with: data) as! [String: Int]
    r.record("keys", obj.keys.sorted().joined(separator: ","))
    r.record("year", obj["year"])
}
