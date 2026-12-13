// SPDX-License-Identifier: Apache-2.0
// A keyed archive round trip.
import Foundation
import ProbeKit

func probe_Foundation_NSRegularExpression_h_archive_roundtrip(_ r: Recorder) {
    func mk(_ p: String, _ o: NSRegularExpression.Options = []) -> NSRegularExpression? { try? NSRegularExpression(pattern: p, options: o) }
    guard let re = mk("[0-9]+x", .allowCommentsAndWhitespace) else { r.record("created", false); return }
    guard let data = try? NSKeyedArchiver.archivedData(withRootObject: re, requiringSecureCoding: true),
          let d = try? NSKeyedUnarchiver.unarchivedObject(ofClass: NSRegularExpression.self, from: data) else { r.record("decoded", false); return }
    r.record("pattern", d.pattern)
    r.record("options", d.options.rawValue)
}
