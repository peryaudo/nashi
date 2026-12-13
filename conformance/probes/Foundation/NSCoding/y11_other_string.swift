// SPDX-License-Identifier: Apache-2.0
// Y11: systemVersion of a reader on an archive of a longer string, before any decode.
import Foundation
import ProbeKit

func probe_Foundation_NSCoding_y11_other_string(_ r: Recorder) {
    guard let data = try? NSKeyedArchiver.archivedData(withRootObject: "a longer string" as NSString, requiringSecureCoding: false),
          let u = try? NSKeyedUnarchiver(forReadingFrom: data) else {
        r.record("opened", false)
        return
    }
    r.record("before", Int(u.systemVersion))
}
