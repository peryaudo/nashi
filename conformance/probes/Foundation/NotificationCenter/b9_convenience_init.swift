// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_NotificationCenter_b9_convenience_init(_ r: Recorder) {
    let sender = NSObject()
    let name = Notification.Name("probe.NotificationCenter.b9_convenience_init.A")
    let convenience = NSNotification(name: name, object: sender)
    let designated = NSNotification(name: name, object: sender, userInfo: nil)
    r.record("inits_same_name", convenience.name == designated.name)
    r.record("inits_same_object", [convenience.object.map { ($0 as AnyObject) === sender } ?? false, designated.object.map { ($0 as AnyObject) === sender } ?? false])
    r.record("inits_userInfo_nil", [convenience.userInfo == nil, designated.userInfo == nil])
}
