// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

private struct NonPropertyListDefaultsValue {}

func probe_Foundation_UserDefaults_set_boundary_property_list_validation(_ r: Recorder) {
    let candidates: [(String, Any)] = [
        ("object", NSObject()),
        ("struct", NonPropertyListDefaultsValue()),
        ("null", NSNull()),
        ("array", [NSObject()]),
        ("dictionary", [7: "value"]),
    ]
    for (name, value) in candidates {
        r.record(name, PropertyListSerialization.propertyList(["value": value], isValidFor: .binary))
    }
}
