// SPDX-License-Identifier: Apache-2.0
// An empty NSData archived and unarchived with NSData allowed: the length.
import Foundation
import ProbeKit

func probe_Foundation_PropertyList_s19_unarchive_standalone_nsdata_empty(_ r: Recorder) {
    let src = NSData()
    do {
        let archived = try NSKeyedArchiver.archivedData(withRootObject: src, requiringSecureCoding: true)
        let back = try NSKeyedUnarchiver.unarchivedObject(ofClasses: [NSData.self], from: archived)
        r.record("length", (back as? NSData)?.length)
    } catch {
        r.record("threw", true)
        r.record("code", (error as NSError).code)
    }
}
