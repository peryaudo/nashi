// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_Bundle_info_identifier_number(_ r: Recorder) {
    let plist = try! PropertyListSerialization.data(
        fromPropertyList: ["CFBundleIdentifier": 42], format: .xml, options: 0)
    let fixture = try! PropertyListSerialization.propertyList(
        from: plist, options: [], format: nil) as! [String: Any]
    r.record("identifierIsString", fixture["CFBundleIdentifier"] is String)
}
