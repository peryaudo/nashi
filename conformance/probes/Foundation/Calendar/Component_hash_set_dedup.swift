// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_Calendar_Component_hash_set_dedup(_ r: Recorder) {
    let values: [Calendar.Component] = [.year, .month, .year, .day, .month]
    r.record("count", Set(values).count)
}
