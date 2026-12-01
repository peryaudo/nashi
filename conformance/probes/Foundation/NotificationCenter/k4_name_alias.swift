// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_NotificationCenter_k4_name_alias(_ r: Recorder) {
    func spelledNS(_ name: NSNotification.Name) -> String { name.rawValue }
    func spelledAlias(_ name: Notification.Name) -> String { name.rawValue }
    let made: Notification.Name = NSNotification.Name("probe.NotificationCenter.k4_name_alias.x")
    let raw: Notification.Name = Notification.Name(rawValue: "probe.NotificationCenter.k4_name_alias.x")
    let text: String = made.rawValue
    r.record("rawValue", text)
    r.record("through_ns_spelling", spelledNS(made))
    r.record("through_alias_spelling", spelledAlias(raw))
    r.record("same_type", Notification.Name.self == NSNotification.Name.self)
    r.record("raw_init_equal", raw == made)
}
