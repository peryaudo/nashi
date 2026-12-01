// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_NotificationCenter_n1_rawValue_other(_ r: Recorder) {
    let long = String(repeating: "ab", count: 700)
    r.record("a", Notification.Name("Z").rawValue)
    r.record("empty", Notification.Name("").rawValue)
    r.record("space_punctuation", Notification.Name("\t-;:\"x\" ").rawValue)
    r.record("non_ascii", Notification.Name("\u{1F600}\u{43F}\u{5D0}").rawValue)
    let longName = Notification.Name(long)
    r.record("long_count", longName.rawValue.count)
    r.record("long_equal", longName.rawValue == long)
}
