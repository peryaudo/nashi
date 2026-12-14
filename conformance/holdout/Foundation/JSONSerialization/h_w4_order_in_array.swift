// SPDX-License-Identifier: Apache-2.0
// W4: the order of the keys written for a dictionary after a number in an array.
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

func probe_Foundation_JSONSerialization_h_w4_order_in_array(_ r: Recorder) {
    let d = dictionary(["kiwi", "fig", "plum", "date", "apple"])
    let text = written([7, d] as NSArray)
    r.record("order", text.map { keyOrder($0.dropFirst(3).dropLast()) })
}
