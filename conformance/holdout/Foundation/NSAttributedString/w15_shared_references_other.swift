// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

private func archiveError(_ error: Error) -> [String: Any] {
    let error = error as NSError
    return ["status": "error", "domain": error.domain, "code": error.code]
}

func probe_Foundation_NSAttributedString_w15_shared_references_other(_ r: Recorder) {
    let shared = NSAttributedString(string: "moss")
    let equal = NSAttributedString(string: "moss")
    let original = NSArray(array: [shared, shared, equal])
    do {
        let data = try NSKeyedArchiver.archivedData(withRootObject: original, requiringSecureCoding: true)
        let decoded = try NSKeyedUnarchiver.unarchivedObject(ofClasses: [NSArray.self, NSAttributedString.self], from: data)
        guard let strings = decoded as? [NSAttributedString], strings.count == 3 else {
            r.record("read_three", false)
            return
        }
        r.record("read_three", true)
        r.record("shared_identity", strings[0] === strings[1])
        r.record("equal_identity", strings[0] === strings[2])
        r.record("equal_value", strings[0].isEqual(to: strings[2]))
    } catch {
        r.record("error", archiveError(error))
    }
}
