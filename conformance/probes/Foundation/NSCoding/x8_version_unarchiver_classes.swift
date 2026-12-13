// SPDX-License-Identifier: Apache-2.0
// X8: version(forClassName:) for several known classes; the answer depends on the class. May end the process.
import Foundation
import ProbeKit

func probe_Foundation_NSCoding_x8_version_unarchiver_classes(_ r: Recorder) {
    guard let data = try? NSKeyedArchiver.archivedData(withRootObject: NSString(string: "s"), requiringSecureCoding: true),
          let u = try? NSKeyedUnarchiver(forReadingFrom: data) else {
        r.record("opened", false)
        return
    }
    r.record("opened", true)
    let c: NSCoder = u
    for name in ["NSString", "NSArray", "NSNumber", "NSDictionary", "NSData"] {
        r.record("v_" + name, c.version(forClassName: name))
    }
}
