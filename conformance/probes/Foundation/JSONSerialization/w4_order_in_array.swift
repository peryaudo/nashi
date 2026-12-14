// SPDX-License-Identifier: Apache-2.0
// W4: the order of the keys written for a dictionary inside an array.
import Foundation
import ProbeKit

/// The keys of the written objects in the order of the text; keys and values hold no comma or colon.
private func keyOrder(_ text: Substring) -> [String] {
    text.split(separator: ",").map { member in
        String(member.split(separator: ":")[0].filter { $0 != "\"" && $0 != "{" && $0 != "[" })
    }
}

private func written(_ value: Any) -> String? {
    (try? JSONSerialization.data(withJSONObject: value, options: [])).map {
        String(decoding: $0, as: UTF8.self)
    }
}

private func dictionary(_ keys: [String]) -> NSDictionary {
    let d = NSMutableDictionary()
    for (i, key) in keys.enumerated() { d.setObject(i, forKey: key as NSString) }
    return d
}

func probe_Foundation_JSONSerialization_w4_order_in_array(_ r: Recorder) {
    let keys = ["zulu", "alpha", "mike", "bravo", "yankee", "charlie"]
    let d = dictionary(keys)
    let order = written([d] as NSArray).map { keyOrder($0[...].dropLast()) }
    r.record("order", order)
    r.record("is_insertion_order", order == keys)
    r.record("is_sorted_order", order == keys.sorted())
    r.record("is_all_keys_order", order == (d.allKeys as? [String]))
    r.record("is_top_level_order", order == written(d).map { keyOrder($0[...]) })
}
