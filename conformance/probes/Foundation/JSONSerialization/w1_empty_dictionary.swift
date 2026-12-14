// SPDX-License-Identifier: Apache-2.0
// W1: the text written for an empty dictionary.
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

func probe_Foundation_JSONSerialization_w1_empty_dictionary(_ r: Recorder) {
    r.record("text", written(NSDictionary()))
}
