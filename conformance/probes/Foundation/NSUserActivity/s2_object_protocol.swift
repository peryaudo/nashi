// SPDX-License-Identifier: Apache-2.0
// NSObject: class membership and selectors an activity answers to.
import Foundation
import ProbeKit

func probe_Foundation_NSUserActivity_s2_object_protocol(_ r: Recorder) {
    let a = NSUserActivity(activityType: "com.example.view")
    let object: any NSObjectProtocol = a
    r.record("kind_of_object", object.isKind(of: NSObject.self))
    r.record("member_of_own", object.isMember(of: NSUserActivity.self))
    r.record("member_of_object", object.isMember(of: NSObject.self))
    let names = ["becomeCurrent", "resignCurrent", "invalidate", "addUserInfoEntriesFromDictionary:", "setTitle:", "userInfo", "setWebpageURL:"]
    r.record("responds", names.map { object.responds(to: NSSelectorFromString($0)) })
}
