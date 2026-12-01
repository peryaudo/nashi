// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_NotificationCenter_n2_equality_other(_ r: Recorder) {
    let x = Notification.Name("q.r")
    let xRaw = Notification.Name(rawValue: "q.r")
    let upper = Notification.Name("Q.R")
    let y = Notification.Name("q.s")
    r.record("init_vs_rawValue_equal", x == xRaw)
    r.record("init_vs_rawValue_hash_equal", x.hashValue == xRaw.hashValue)
    r.record("case_equal", x == upper)
    r.record("different_equal", x == y)
    r.record("set_count", Set([x, xRaw, y]).count)
}
