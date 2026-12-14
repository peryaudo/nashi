// SPDX-License-Identifier: Apache-2.0
// W3: whether the written key order follows the order of insertion.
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

func probe_Foundation_JSONSerialization_w3_reversed_insertion(_ r: Recorder) {
    let keys = ["zulu", "alpha", "mike", "bravo", "yankee", "charlie"]
    let forward = written(dictionary(keys)).map { keyOrder($0[...]) }
    let backward = written(dictionary(keys.reversed())).map { keyOrder($0[...]) }
    r.record("forward", forward)
    r.record("backward", backward)
    r.record("same", forward == backward)
}
