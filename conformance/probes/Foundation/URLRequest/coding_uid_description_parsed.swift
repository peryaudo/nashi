// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

// Addresses differ from run to run, so each one is replaced by a mark.
private func masked(_ s: String) -> String {
    var out = ""
    var rest = Substring(s)
    while let at = rest.range(of: "0x") {
        out += rest[..<at.upperBound] + "#"
        rest = rest[at.upperBound...].drop { $0.isHexDigit }
    }
    return out + rest
}
private func record(_ r: Recorder, _ key: String, _ value: Any) {
    r.record(key + "_isDictionary", value is [String: Any])
    r.record(key + "_describing", masked(String(describing: value)))
    r.record(key + "_reflecting", masked(String(reflecting: value)))
}

func probe_Foundation_URLRequest_coding_uid_description_parsed(_ r: Recorder) {
    let values = [0, 1, 7, 255, 65536]
    var xml = "<?xml version=\"1.0\" encoding=\"UTF-8\"?><plist version=\"1.0\"><array>"
    for v in values { xml += "<dict><key>CF$UID</key><integer>\(v)</integer></dict>" }
    xml += "</array></plist>"
    let list = try? PropertyListSerialization.propertyList(from: Data(xml.utf8), options: [], format: nil)
    r.record("parsedCount", (list as? [Any])?.count)
    guard let items = list as? [Any], items.count == values.count else { return }
    for (v, item) in zip(values, items) { record(r, "uid_\(v)", item) }
}
