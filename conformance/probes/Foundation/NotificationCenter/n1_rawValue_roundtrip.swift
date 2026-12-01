// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_NotificationCenter_n1_rawValue_roundtrip(_ r: Recorder) {
    let long = String(repeating: "x", count: 1000)
    r.record("a", Notification.Name("a").rawValue)
    r.record("empty", Notification.Name("").rawValue)
    r.record("space_punctuation", Notification.Name("a b, c!?").rawValue)
    r.record("non_ascii", Notification.Name("\u{65E5}\u{672C}\u{8A9E}\u{E9}").rawValue)
    let longName = Notification.Name(long)
    r.record("long_count", longName.rawValue.count)
    r.record("long_equal", longName.rawValue == long)
}
