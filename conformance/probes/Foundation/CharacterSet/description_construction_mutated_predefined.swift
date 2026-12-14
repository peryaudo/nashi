// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_CharacterSet_description_construction_mutated_predefined(_ r: Recorder) {
    var set = CharacterSet.letters
    set.remove("a")
    set.insert("!")
    for (key, value) in [("original", set), ("inverse", set.inverted)] {
        let text = [value.description, value.debugDescription, String(describing: value), "\(value)"]
        r.record(key, text.map { $0.contains("0x") ? nil : $0 })
        r.record(key + "AddressMarker", text.map { $0.contains("0x") })
    }
}
