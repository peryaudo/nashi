// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

private func archiveError(_ error: Error) -> [String: Any] {
    let error = error as NSError
    return ["status": "error", "domain": error.domain, "code": error.code]
}

final class AttributedNonsecure_ordinary_read_other: NSObject, NSCoding {
    let payload: Int
    init(_ payload: Int) { self.payload = payload }
    required init?(coder: NSCoder) { payload = coder.decodeInteger(forKey: "payload") }
    func encode(with coder: NSCoder) { coder.encode(payload, forKey: "payload") }
}

func probe_Foundation_NSAttributedString_w14_nonsecure_ordinary_read_other(_ r: Recorder) {
    let k = NSAttributedString.Key("w.alt")
    let original = NSAttributedString(string: "elm", attributes: [k: AttributedNonsecure_ordinary_read_other(9)])
    do {
        let data = try NSKeyedArchiver.archivedData(withRootObject: original, requiringSecureCoding: false)
        r.record("wrote_archive", true)
        let reader = try NSKeyedUnarchiver(forReadingFrom: data)
        reader.requiresSecureCoding = false
        defer { reader.finishDecoding() }
        let decoded = reader.decodeObject(forKey: NSKeyedArchiveRootObjectKey) as? NSAttributedString
        r.record("decoded", decoded != nil)
        r.record("payload", (decoded?.attribute(k, at: 0, effectiveRange: nil) as? AttributedNonsecure_ordinary_read_other)?.payload)
    } catch {
        r.record("error", archiveError(error))
    }
}
