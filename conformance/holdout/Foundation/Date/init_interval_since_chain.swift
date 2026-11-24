// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_Date_init_interval_since_chain(_ r: Recorder) {
    let first = Date(timeInterval: 30, since: Date(timeIntervalSince1970: 0))
    let second = Date(timeInterval: -45, since: first)
    r.record("first", first.timeIntervalSince1970)
    r.record("second", second.timeIntervalSince1970)
    r.record("secondBeforeFirst", second < first)
}
