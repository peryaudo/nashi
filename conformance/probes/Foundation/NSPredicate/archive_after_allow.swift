// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_NSPredicate_archive_after_allow(_ r: Recorder) {
    let original = NSPredicate(format: "a == 1")
    do {
        let data = try NSKeyedArchiver.archivedData(withRootObject: original, requiringSecureCoding: true)
        guard let decoded = try NSKeyedUnarchiver.unarchivedObject(ofClass: NSPredicate.self, from: data) else {
            r.record("decoded", false)
            return
        }
        r.record("decoded", true)
        decoded.allowEvaluation()
        r.record("matches", decoded.evaluate(with: ["a": 1]))
        r.record("misses", decoded.evaluate(with: ["a": 0]))
    } catch {
        r.record("decoded", false)
    }
}
