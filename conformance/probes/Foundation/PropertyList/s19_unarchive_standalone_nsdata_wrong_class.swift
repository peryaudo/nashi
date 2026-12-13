// SPDX-License-Identifier: Apache-2.0
// A standalone NSData unarchived with only NSString allowed: whether it throws and the code.
import Foundation
import ProbeKit

func probe_Foundation_PropertyList_s19_unarchive_standalone_nsdata_wrong_class(_ r: Recorder) {
    let src = NSData(data: Data([9]))
    do {
        let archived = try NSKeyedArchiver.archivedData(withRootObject: src, requiringSecureCoding: true)
        let back = try NSKeyedUnarchiver.unarchivedObject(ofClasses: [NSString.self], from: archived)
        r.record("threw", false)
        r.record("is_nil", back == nil)
    } catch {
        r.record("threw", true)
        r.record("code", (error as NSError).code)
    }
}
