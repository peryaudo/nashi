// SPDX-License-Identifier: Apache-2.0
// C4: a keyed archive round trip.
import Foundation
import ProbeKit

func probe_Foundation_NSRegularExpression_c4_archive_roundtrip(_ r: Recorder) {
    func mk(_ p: String, _ o: NSRegularExpression.Options = []) -> NSRegularExpression? { try? NSRegularExpression(pattern: p, options: o) }
    guard let re = mk("(a)b", [.caseInsensitive, .anchorsMatchLines]) else { r.record("created", false); return }
    guard let data = try? NSKeyedArchiver.archivedData(withRootObject: re, requiringSecureCoding: true) else { r.record("archived", false); return }
    guard let d = try? NSKeyedUnarchiver.unarchivedObject(ofClass: NSRegularExpression.self, from: data) else { r.record("unarchived", false); return }
    r.record("pattern", d.pattern)
    r.record("options", d.options.rawValue)
    r.record("groups", d.numberOfCaptureGroups)
    r.record("isEqual", d.isEqual(re))
}
