// SPDX-License-Identifier: Apache-2.0
// NSObject: selectors of property accessors an activity answers to.
import Foundation
import ProbeKit

func probe_Foundation_NSUserActivity_s2_object_protocol_other(_ r: Recorder) {
    let a = NSUserActivity(activityType: "org.sample.s")
    let object: any NSObjectProtocol = a
    let names = ["title", "setUserInfo:", "webpageURL", "setNeedsSave:", "delegate"]
    r.record("responds", names.map { object.responds(to: NSSelectorFromString($0)) })
    r.record("kind_of_object", object.isKind(of: NSObject.self))
}
