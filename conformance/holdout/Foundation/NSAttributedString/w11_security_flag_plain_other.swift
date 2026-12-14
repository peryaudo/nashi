// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

private func archiveError(_ error: Error) -> [String: Any] {
    let error = error as NSError
    return ["status": "error", "domain": error.domain, "code": error.code]
}

func probe_Foundation_NSAttributedString_w11_security_flag_plain_other(_ r: Recorder) {
    let originals: [NSAttributedString] = [NSAttributedString(string: "moss"), NSMutableAttributedString(string: "moss")]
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
