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

func probe_Foundation_URLRequest_coding_uid_description_archive_root(_ r: Recorder) {
    let request = NSURLRequest(url: URL(string: "https://example.com/a")!)
    let archiver = NSKeyedArchiver(requiringSecureCoding: true)
    archiver.outputFormat = .xml
    archiver.encode(request, forKey: "root")
    archiver.finishEncoding()
    let plist = try? PropertyListSerialization.propertyList(from: archiver.encodedData, options: [], format: nil)
    let top = (plist as? [String: Any])?["$top"] as? [String: Any]
    r.record("found", top?["root"] != nil)
    if let root = top?["root"] { record(r, "root", root) }
}
