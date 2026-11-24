// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_Calendar_SearchDirection_hash_set_dedup(_ r: Recorder) {
    let values: [Calendar.SearchDirection] = [.forward, .backward, .forward]
    r.record("count", Set(values).count)
}
