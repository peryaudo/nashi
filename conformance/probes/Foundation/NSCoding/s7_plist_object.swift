// SPDX-License-Identifier: Apache-2.0
// S7: decodePropertyList(forKey:) of a key holding an object of a probe class: nil or not, and
// error.
import Foundation
import ProbeKit

/// The archive an archiver from init(requiringSecureCoding: true) makes of what `body` encodes.
private func keyedArchive(_ body: (NSKeyedArchiver) -> Void) -> Data {
    let archiver = NSKeyedArchiver(requiringSecureCoding: true)
    body(archiver)
    archiver.finishEncoding()
    return archiver.encodedData
}

/// An unarchiver from init(forReadingFrom:), or nil if it threw.
private func reader(_ data: Data) -> NSKeyedUnarchiver? {
    try? NSKeyedUnarchiver(forReadingFrom: data)
}

/// An error as its domain and code only.
private func errorInfo(_ error: (any Error)?) -> [String: Any]? {
    guard let error = error else { return nil }
    let ns = error as NSError
    return ["domain": ns.domain, "code": ns.code]
}

final class NSC_s7_plist_object_Thing: NSObject, NSSecureCoding {
    static var supportsSecureCoding: Bool { true }
    override init() {
        super.init()
    }
    init?(coder: NSCoder) {
        super.init()
    }
    func encode(with coder: NSCoder) {
        coder.encode(Int(1), forKey: "v")
    }
}

func probe_Foundation_NSCoding_s7_plist_object(_ r: Recorder) {
    let data = keyedArchive { a in a.encode(NSC_s7_plist_object_Thing(), forKey: "p") }
    guard let u = reader(data) else {
        r.record("opened", false)
        return
    }
    r.record("opened", true)
    let value = u.decodePropertyList(forKey: "p")
    r.record("value_is_nil", value == nil)
    r.record("error", errorInfo(u.error))
}
