// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_CharacterSet_h_description_5(_ r: Recorder) {
    let set: CharacterSet = CharacterSet(charactersIn: "xy")
    let reference = set as NSCharacterSet
    let forms = [set.description, set.debugDescription, String(describing: set), "\(set)",
                 reference.description, reference.debugDescription, String(describing: reference), "\(reference)"]
    r.record("containsAddressMarker", forms.map { $0.contains("0x") })
    r.record("stableText", forms.map { $0.contains("0x") ? nil : $0 })
}
