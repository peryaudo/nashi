// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

private func archiveError(_ error: Error) -> [String: Any] {
    let error = error as NSError
    return ["status": "error", "domain": error.domain, "code": error.code]
}

final class AttributedNonsecure_secure_read: NSObject, NSCoding {
    let payload: Int
    init(_ payload: Int) { self.payload = payload }
    required init?(coder: NSCoder) { payload = coder.decodeInteger(forKey: "payload") }
    func encode(with coder: NSCoder) { coder.encode(payload, forKey: "payload") }
}

func probe_Foundation_NSAttributedString_w14_nonsecure_secure_read(_ r: Recorder) {
    let k = NSAttributedString.Key("w.k")
    let original = NSAttributedString(string: "ab", attributes: [k: AttributedNonsecure_secure_read(3)])
    do {
        let data = try NSKeyedArchiver.archivedData(withRootObject: original, requiringSecureCoding: false)
        r.record("wrote_archive", true)
        let decoded = try NSKeyedUnarchiver.unarchivedObject(ofClasses: [NSAttributedString.self, AttributedNonsecure_secure_read.self], from: data) as? NSAttributedString
        r.record("decoded", decoded != nil)
        r.record("payload", (decoded?.attribute(k, at: 0, effectiveRange: nil) as? AttributedNonsecure_secure_read)?.payload)
    } catch {
        r.record("error", archiveError(error))
    }
}
