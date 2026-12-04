// SPDX-License-Identifier: Apache-2.0
// F5: failWithError(_:) twice in one init(coder:) (codes 42 and 43): error of the unarchiver
// afterwards, and decodeInteger of another key holding 5.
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

final class NSC_f5_fail_twice_Failer: NSObject, NSSecureCoding {
    nonisolated(unsafe) static var log: [String: Any] = [:]
    static var supportsSecureCoding: Bool { true }
    override init() {
        super.init()
    }
    init?(coder: NSCoder) {
        coder.failWithError(NSError(domain: "probe.f", code: 42))
        coder.failWithError(NSError(domain: "probe.f", code: 43))
        return nil
    }
    func encode(with coder: NSCoder) {
        coder.encode(Int(3), forKey: "v")
    }
}

func probe_Foundation_NSCoding_f5_fail_twice(_ r: Recorder) {
    let data = keyedArchive { a in
        a.encode(NSC_f5_fail_twice_Failer(), forKey: "c")
        a.encode(Int(5), forKey: "five")
    }
    guard let u = reader(data) else {
        r.record("opened", false)
        return
    }
    r.record("opened", true)
    let object = u.decodeObject(of: NSC_f5_fail_twice_Failer.self, forKey: "c")
    r.record("object_is_nil", object == nil)
    r.record("error", errorInfo(u.error))
    r.record("five", u.decodeInteger(forKey: "five"))
}
