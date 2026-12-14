// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

private func archiveError(_ error: Error) -> [String: Any] {
    let error = error as NSError
    return ["status": "error", "domain": error.domain, "code": error.code]
}

final class Attributedw13_custom_explicit_other: NSObject, NSSecureCoding {
    static var supportsSecureCoding: Bool { true }
    let payload: Int
    init(_ payload: Int) { self.payload = payload }
    required init?(coder: NSCoder) { payload = coder.decodeInteger(forKey: "payload") }
    func encode(with coder: NSCoder) { coder.encode(payload, forKey: "payload") }
}

func probe_Foundation_NSAttributedString_w13_custom_explicit_other(_ r: Recorder) {
    let k = NSAttributedString.Key("w.alt")
    let original = NSAttributedString(string: "elm", attributes: [k: Attributedw13_custom_explicit_other(8)])
    do {
        let data = try NSKeyedArchiver.archivedData(withRootObject: original, requiringSecureCoding: true)
        let decoded = try NSKeyedUnarchiver.unarchivedObject(ofClasses: [NSAttributedString.self, Attributedw13_custom_explicit_other.self], from: data) as? NSAttributedString
        r.record("decoded", decoded != nil)
        r.record("payload", (decoded?.attribute(k, at: 0, effectiveRange: nil) as? Attributedw13_custom_explicit_other)?.payload)
    } catch {
        r.record("error", archiveError(error))
    }
}
