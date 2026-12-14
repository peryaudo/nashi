// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

private func archiveError(_ error: Error) -> [String: Any] {
    let error = error as NSError
    return ["status": "error", "domain": error.domain, "code": error.code]
}

final class AttributedNonsecure_secure_write_other: NSObject, NSCoding {
    let payload: Int
    init(_ payload: Int) { self.payload = payload }
    required init?(coder: NSCoder) { payload = coder.decodeInteger(forKey: "payload") }
    func encode(with coder: NSCoder) { coder.encode(payload, forKey: "payload") }
}

func probe_Foundation_NSAttributedString_w14_nonsecure_secure_write_other(_ r: Recorder) {
    let k = NSAttributedString.Key("w.alt")
    let original = NSAttributedString(string: "elm", attributes: [k: AttributedNonsecure_secure_write_other(9)])
    do {
        let data = try NSKeyedArchiver.archivedData(withRootObject: original, requiringSecureCoding: true)
        r.record("wrote_archive", true)
        r.record("archived", !data.isEmpty)
    } catch {
        r.record("error", archiveError(error))
    }
}
