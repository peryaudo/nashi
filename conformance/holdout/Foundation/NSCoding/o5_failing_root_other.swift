// SPDX-License-Identifier: Apache-2.0
// O5: as the public probe o5_failing_root, with init(coder:) failing for the missing key
// "needed" and a string encoded: threw (domain and code) or nil.
import Foundation
import ProbeKit

/// An error as its domain and code only.
private func errorInfo(_ error: (any Error)?) -> [String: Any]? {
    guard let error = error else { return nil }
    let ns = error as NSError
    return ["domain": ns.domain, "code": ns.code]
}

final class NSC_o5_failing_root_other_Fails: NSObject, NSSecureCoding {
    static var supportsSecureCoding: Bool { true }
    override init() {
        super.init()
    }
    init?(coder: NSCoder) {
        guard coder.containsValue(forKey: "needed") else { return nil }
        super.init()
    }
    func encode(with coder: NSCoder) {
        coder.encode(NSString(string: "x"), forKey: "extra")
    }
}

func probe_Foundation_NSCoding_o5_failing_root_other(_ r: Recorder) {
    let root = NSC_o5_failing_root_other_Fails()
    let data = (try? NSKeyedArchiver.archivedData(withRootObject: root, requiringSecureCoding: true)) ?? Data()
    var threw = false
    var caught: (any Error)? = nil
    var result: NSC_o5_failing_root_other_Fails? = nil
    do {
        result = try NSKeyedUnarchiver.unarchivedObject(ofClass: NSC_o5_failing_root_other_Fails.self, from: data)
    } catch {
        threw = true
        caught = error
    }
    r.record("threw", threw)
    r.record("error", errorInfo(caught))
    r.record("result_is_nil", result == nil)
}
