// SPDX-License-Identifier: Apache-2.0
// X8: version(forClassName:) for several known classes; the answer depends on the class. May end the process.
import Foundation
import ProbeKit

func probe_Foundation_NSCoding_x8_version_archiver_classes(_ r: Recorder) {
    let a = NSKeyedArchiver(requiringSecureCoding: false)
    a.encode(Int(1), forKey: "k")
    let c: NSCoder = a
    for name in ["NSString", "NSArray", "NSNumber", "NSDictionary", "NSData"] {
        r.record("v_" + name, c.version(forClassName: name))
    }
}
