// SPDX-License-Identifier: Apache-2.0
// Y11: a reader of an archive of a string through unarchivedObject(ofClass:from:), the string other than in the public probes.
import Foundation
import ProbeKit

func probe_Foundation_NSCoding_y11_fresh_reader_other(_ r: Recorder) {
    guard let data = try? NSKeyedArchiver.archivedData(withRootObject: NSString(string: "other text"), requiringSecureCoding: true) else {
        r.record("archived", false)
        return
    }
    let object = try? NSKeyedUnarchiver.unarchivedObject(ofClass: NSString.self, from: data)
    r.record("text", object.map { String(describing: $0) })
}
