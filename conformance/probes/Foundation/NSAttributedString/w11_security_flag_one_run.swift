// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

private func archiveError(_ error: Error) -> [String: Any] {
    let error = error as NSError
    return ["status": "error", "domain": error.domain, "code": error.code]
}

func probe_Foundation_NSAttributedString_w11_security_flag_one_run(_ r: Recorder) {
    let k = NSAttributedString.Key("w.k")

    let originals: [NSAttributedString] = [NSAttributedString(string: "abc", attributes: [k: 1]), NSMutableAttributedString(string: "abc", attributes: [k: 1])]
    for (name, original) in zip(["immutable", "mutable"], originals) {
        do {
            let ordinary = try NSKeyedArchiver.archivedData(withRootObject: original, requiringSecureCoding: false)
            let secure = try NSKeyedArchiver.archivedData(withRootObject: original, requiringSecureCoding: true)
            r.record(name, ordinary == secure)
        } catch {
            r.record(name, archiveError(error))
        }
    }
}
