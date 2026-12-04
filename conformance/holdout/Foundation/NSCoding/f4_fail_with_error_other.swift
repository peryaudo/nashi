// SPDX-License-Identifier: Apache-2.0
// F4: as the public probe f4_fail_with_error, with NSError(domain: "probe.g", code: -1).
import Foundation
import ProbeKit

/// An error as its domain and code only.
private func errorInfo(_ error: (any Error)?) -> [String: Any]? {
    guard let error = error else { return nil }
    let ns = error as NSError
    return ["domain": ns.domain, "code": ns.code]
}

final class NSC_f4_fail_with_error_other_Failer: NSObject, NSSecureCoding {
    nonisolated(unsafe) static var log: [String: Any] = [:]
    static var supportsSecureCoding: Bool { true }
    override init() {
        super.init()
    }
    init?(coder: NSCoder) {
        coder.failWithError(NSError(domain: "probe.g", code: -1))
        return nil
    }
    func encode(with coder: NSCoder) {
        coder.encode(Int(3), forKey: "v")
    }
}

func probe_Foundation_NSCoding_f4_fail_with_error_other(_ r: Recorder) {
    let data = (try? NSKeyedArchiver.archivedData(withRootObject: NSC_f4_fail_with_error_other_Failer(), requiringSecureCoding: true)) ?? Data()
    var threw = false
    var caught: (any Error)? = nil
    do {
        _ = try NSKeyedUnarchiver.unarchivedObject(ofClass: NSC_f4_fail_with_error_other_Failer.self, from: data)
    } catch {
        threw = true
        caught = error
    }
    r.record("threw", threw)
    r.record("error", errorInfo(caught))
}
