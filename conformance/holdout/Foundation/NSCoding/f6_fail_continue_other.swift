// SPDX-License-Identifier: Apache-2.0
// F6: as the public probe f6_fail_continue, with the error code 5 of "probe.g" and its own
// key holding 11: the value it read, and whether the decode returned the object.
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

final class NSC_f6_fail_continue_other_Failer: NSObject, NSSecureCoding {
    nonisolated(unsafe) static var log: [String: Any] = [:]
    static var supportsSecureCoding: Bool { true }
    override init() {
        super.init()
    }
    init?(coder: NSCoder) {
        coder.failWithError(NSError(domain: "probe.g", code: 5))
        NSC_f6_fail_continue_other_Failer.log["v"] = coder.decodeInteger(forKey: "v")
        super.init()
    }
    func encode(with coder: NSCoder) {
        coder.encode(Int(11), forKey: "v")
    }
}

func probe_Foundation_NSCoding_f6_fail_continue_other(_ r: Recorder) {
    NSC_f6_fail_continue_other_Failer.log = [:]
    let data = keyedArchive { a in a.encode(NSC_f6_fail_continue_other_Failer(), forKey: "c") }
    guard let u = reader(data) else {
        r.record("opened", false)
        return
    }
    r.record("opened", true)
    let object = u.decodeObject(of: NSC_f6_fail_continue_other_Failer.self, forKey: "c")
    r.record("inside_init", NSC_f6_fail_continue_other_Failer.log)
    r.record("object_is_nil", object == nil)
    r.record("error", errorInfo(u.error))
    NSC_f6_fail_continue_other_Failer.log = [:]
}
