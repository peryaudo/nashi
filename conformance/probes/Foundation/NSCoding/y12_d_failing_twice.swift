// SPDX-License-Identifier: Apache-2.0
// Y12 (d): an init(coder:) that calls failWithError and returns an instance, read twice with decodeTopLevelObject.
import Foundation
import ProbeKit

/// An error as its domain and code only.
private func errorInfo(_ error: (any Error)?) -> [String: Any]? {
    guard let error = error else { return nil }
    let ns = error as NSError
    return ["domain": ns.domain, "code": ns.code]
}

final class NSC_y12_d_failing_twice_Failer: NSObject, NSSecureCoding {
    nonisolated(unsafe) static var calls = 0
    static var supportsSecureCoding: Bool { true }
    override init() {
        super.init()
    }
    init?(coder: NSCoder) {
        NSC_y12_d_failing_twice_Failer.calls += 1
        super.init()
        coder.failWithError(NSError(domain: "probe.y12", code: 9))
    }
    func encode(with coder: NSCoder) {
        coder.encode(NSString(string: "v"), forKey: "v")
    }
}

func probe_Foundation_NSCoding_y12_d_failing_twice(_ r: Recorder) {
    let archiver = NSKeyedArchiver(requiringSecureCoding: true)
    archiver.encode(NSC_y12_d_failing_twice_Failer(), forKey: "k")
    archiver.finishEncoding()
    NSC_y12_d_failing_twice_Failer.calls = 0
    guard let u = try? NSKeyedUnarchiver(forReadingFrom: archiver.encodedData) else {
        r.record("opened", false)
        return
    }
    for i in 1...2 {
        var threw = false
        var caught: (any Error)? = nil
        var result: NSC_y12_d_failing_twice_Failer? = nil
        do {
            result = try u.decodeTopLevelObject(of: NSC_y12_d_failing_twice_Failer.self, forKey: "k")
        } catch {
            threw = true
            caught = error
        }
        r.record("call\(i)_threw", threw)
        r.record("call\(i)_error", errorInfo(caught))
        r.record("call\(i)_result_is_nil", result == nil)
    }
    r.record("calls", NSC_y12_d_failing_twice_Failer.calls)
}
