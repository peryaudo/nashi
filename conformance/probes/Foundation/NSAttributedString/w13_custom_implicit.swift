// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

private func archiveError(_ error: Error) -> [String: Any] {
    let error = error as NSError
    return ["status": "error", "domain": error.domain, "code": error.code]
}

final class Attributedw13_custom_implicit: NSObject, NSSecureCoding {
    static var supportsSecureCoding: Bool { true }
    let payload: Int
    init(_ payload: Int) { self.payload = payload }
    required init?(coder: NSCoder) { payload = coder.decodeInteger(forKey: "payload") }
    func encode(with coder: NSCoder) { coder.encode(payload, forKey: "payload") }
}

func probe_Foundation_NSAttributedString_w13_custom_implicit(_ r: Recorder) {
    let k = NSAttributedString.Key("w.k")
    let original = NSAttributedString(string: "ab", attributes: [k: Attributedw13_custom_implicit(2)])
    do {
        let data = try NSKeyedArchiver.archivedData(withRootObject: original, requiringSecureCoding: true)
        let decoded = try NSKeyedUnarchiver.unarchivedObject(ofClass: NSAttributedString.self, from: data)
        r.record("decoded", decoded != nil)
        r.record("payload", (decoded?.attribute(k, at: 0, effectiveRange: nil) as? Attributedw13_custom_implicit)?.payload)
    } catch {
        r.record("error", archiveError(error))
    }
}
