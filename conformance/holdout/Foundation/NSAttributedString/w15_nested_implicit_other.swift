// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

private func archiveError(_ error: Error) -> [String: Any] {
    let error = error as NSError
    return ["status": "error", "domain": error.domain, "code": error.code]
}

func probe_Foundation_NSAttributedString_w15_nested_implicit_other(_ r: Recorder) {
    let k = NSAttributedString.Key("w.alt")
    let nested = NSAttributedString(string: "moss")
    let original = NSAttributedString(string: "elm", attributes: [k: nested])
    do {
        let data = try NSKeyedArchiver.archivedData(withRootObject: original, requiringSecureCoding: true)
        let decoded = try NSKeyedUnarchiver.unarchivedObject(ofClass: NSAttributedString.self, from: data)
        let value = decoded?.attribute(k, at: 0, effectiveRange: nil) as? NSAttributedString
        r.record("decoded", decoded != nil)
        r.record("nested_text", value?.string)
        r.record("nested_equal", value?.isEqual(to: nested))
    } catch {
        r.record("error", archiveError(error))
    }
}
