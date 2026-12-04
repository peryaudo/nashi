// SPDX-License-Identifier: Apache-2.0
// F5: as the public probe f5_fail_twice, with the codes 7 and 8 of the domain "probe.g":
// error of the unarchiver afterwards, and decodeInteger of another key holding 9.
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

final class NSC_f5_fail_twice_other_Failer: NSObject, NSSecureCoding {
    nonisolated(unsafe) static var log: [String: Any] = [:]
    static var supportsSecureCoding: Bool { true }
    override init() {
        super.init()
    }
    init?(coder: NSCoder) {
        coder.failWithError(NSError(domain: "probe.g", code: 7))
        coder.failWithError(NSError(domain: "probe.g", code: 8))
        return nil
    }
    func encode(with coder: NSCoder) {
        coder.encode(Int(2), forKey: "v")
    }
}

func probe_Foundation_NSCoding_f5_fail_twice_other(_ r: Recorder) {
    let data = keyedArchive { a in
        a.encode(NSC_f5_fail_twice_other_Failer(), forKey: "c")
        a.encode(Int(9), forKey: "five")
    }
    guard let u = reader(data) else {
        r.record("opened", false)
        return
    }
    r.record("opened", true)
    let object = u.decodeObject(of: NSC_f5_fail_twice_other_Failer.self, forKey: "c")
    r.record("object_is_nil", object == nil)
    r.record("error", errorInfo(u.error))
    r.record("five", u.decodeInteger(forKey: "five"))
}
