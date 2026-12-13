// SPDX-License-Identifier: Apache-2.0
// A standalone NSData archived with secure coding and unarchived with NSData allowed: the bytes and whether the object is NSData.
import Foundation
import ProbeKit

func probe_Foundation_PropertyList_s19_unarchive_standalone_nsdata(_ r: Recorder) {
    let src = NSData(data: Data([1, 2, 3]))
    do {
        let archived = try NSKeyedArchiver.archivedData(withRootObject: src, requiringSecureCoding: true)
        let back = try NSKeyedUnarchiver.unarchivedObject(ofClasses: [NSData.self], from: archived)
        if let d = back as? NSData {
            r.record("bytes", Array(d as Data).map { Int($0) })
            r.record("is_nsdata", true)
        } else { r.record("is_nsdata", false) }
    } catch {
        r.record("threw", true)
        r.record("code", (error as NSError).code)
    }
}
