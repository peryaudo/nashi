// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_CharacterSet_description_construction_range(_ r: Recorder) {
    let set = CharacterSet(charactersIn: "d"..."h")
    for (key, value) in [("original", set), ("inverse", set.inverted)] {
        let text = [value.description, value.debugDescription, String(describing: value), "\(value)"]
        r.record(key, text.map { $0.contains("0x") ? nil : $0 })
        r.record(key + "AddressMarker", text.map { $0.contains("0x") })
    }
}
