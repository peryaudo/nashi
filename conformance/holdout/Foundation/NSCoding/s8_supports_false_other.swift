// SPDX-License-Identifier: Apache-2.0
// S8: as the public probe s8_supports_false, with a class encoding a string: a class adopting
// NSSecureCoding whose supportsSecureCoding is false, as the root with secure coding: threw
// (domain and code). May end the process.
import Foundation
import ProbeKit

/// An error as its domain and code only.
private func errorInfo(_ error: (any Error)?) -> [String: Any]? {
    guard let error = error else { return nil }
    let ns = error as NSError
    return ["domain": ns.domain, "code": ns.code]
}

final class NSC_s8_supports_false_other_Refuses: NSObject, NSSecureCoding {
    static var supportsSecureCoding: Bool { false }
    override init() {
        super.init()
    }
    init?(coder: NSCoder) {
        super.init()
    }
    func encode(with coder: NSCoder) {
        coder.encode(NSString(string: "r"), forKey: "s")
    }
}

func probe_Foundation_NSCoding_s8_supports_false_other(_ r: Recorder) {
    var threw = false
    var caught: (any Error)? = nil
    var data: Data? = nil
    do {
        data = try NSKeyedArchiver.archivedData(withRootObject: NSC_s8_supports_false_other_Refuses(), requiringSecureCoding: true)
    } catch {
        threw = true
        caught = error
    }
    r.record("threw", threw)
    r.record("error", errorInfo(caught))
    r.record("data_length_positive", data.map { $0.count > 0 })
}
