// SPDX-License-Identifier: Apache-2.0
// F1: init(forReadingFrom:) with a real archive whose $archiver is "Other": whether it threw
// (domain and code), and where it did not, the root and error afterwards.
import Foundation
import ProbeKit

/// An error as its domain and code only.
private func errorInfo(_ error: (any Error)?) -> [String: Any]? {
    guard let error = error else { return nil }
    let ns = error as NSError
    return ["domain": ns.domain, "code": ns.code]
}

/// The archive an archiver from init(requiringSecureCoding: true) makes of what `body` encodes.
private func keyedArchive(_ body: (NSKeyedArchiver) -> Void) -> Data {
    let archiver = NSKeyedArchiver(requiringSecureCoding: true)
    body(archiver)
    archiver.finishEncoding()
    return archiver.encodedData
}

func probe_Foundation_NSCoding_f1_archiver_other(_ r: Recorder) {
    let real = keyedArchive { a in a.encode(NSString(string: "r"), forKey: "root") }
    var top = (try? PropertyListSerialization.propertyList(from: real, options: [], format: nil)) as? [String: Any] ?? [:]
    top["$archiver"] = "Other"
    let input = (try? PropertyListSerialization.data(fromPropertyList: top, format: .binary, options: 0)) ?? Data()
    r.record("input_made", !input.isEmpty)

    var threw = false
    var caught: (any Error)? = nil
    var u: NSKeyedUnarchiver? = nil
    do {
        u = try NSKeyedUnarchiver(forReadingFrom: input)
    } catch {
        threw = true
        caught = error
    }
    r.record("threw", threw)
    r.record("error", errorInfo(caught))
    if let u = u {
        let root = u.decodeObject(of: NSString.self, forKey: "root")
        r.record("root", root.map { $0 as String })
        r.record("error_after", errorInfo(u.error))
    }
}
