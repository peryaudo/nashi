// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

private func archiveError(_ error: Error) -> [String: Any] {
    let error = error as NSError
    return ["status": "error", "domain": error.domain, "code": error.code]
}

private func makeRuns(_ text: String, _ parts: [(Int, [NSAttributedString.Key: Any])])
    -> NSMutableAttributedString {
    let result = NSMutableAttributedString(string: text)
    var start = 0
    for (length, attributes) in parts {
        result.setAttributes(attributes, range: NSRange(location: start, length: length))
        start += length
    }
    return result
}

func probe_Foundation_NSAttributedString_w11_security_flag_several_runs_other(_ r: Recorder) {
    let k = NSAttributedString.Key("w.alt")
    let j = NSAttributedString.Key("w.extra")
    let mutable = makeRuns("starlit", [(1, [k: 4]), (3, [k: 8]), (3, [k: 9, j: "v"])])

    let originals: [NSAttributedString] = [NSAttributedString(attributedString: mutable), mutable]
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
