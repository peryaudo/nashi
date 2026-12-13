// SPDX-License-Identifier: Apache-2.0
// X8: version(forClassName:) on unarchiver. May end the process.
// Holdout twin: other inputs.
import Foundation
import ProbeKit

func probe_Foundation_NSCoding_x8_version_unarchiver_other(_ r: Recorder) {
    guard let data = try? NSKeyedArchiver.archivedData(withRootObject: NSString(string: "s"), requiringSecureCoding: true),
          let u = try? NSKeyedUnarchiver(forReadingFrom: data) else {
        r.record("opened", false)
        return
    }
    r.record("opened", true)
    let c: NSCoder = u
    let known = c.version(forClassName: "NSNumber")
    r.record("known", known)
    r.record("known_is_notfound", known == NSNotFound)
    let unknown = c.version(forClassName: "probe.NoSuchClassX")
    r.record("unknown", unknown)
    r.record("unknown_is_notfound", unknown == NSNotFound)
}
