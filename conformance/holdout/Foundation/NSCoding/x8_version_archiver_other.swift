// SPDX-License-Identifier: Apache-2.0
// X8: version(forClassName:) on archiver. May end the process.
// Holdout twin: other inputs.
import Foundation
import ProbeKit

func probe_Foundation_NSCoding_x8_version_archiver_other(_ r: Recorder) {
    let a = NSKeyedArchiver(requiringSecureCoding: false)
    a.encode(Int(1), forKey: "k")
    let c: NSCoder = a
    let known = c.version(forClassName: "NSNumber")
    r.record("known", known)
    r.record("known_is_notfound", known == NSNotFound)
    let unknown = c.version(forClassName: "probe.NoSuchClassX")
    r.record("unknown", unknown)
    r.record("unknown_is_notfound", unknown == NSNotFound)
}
