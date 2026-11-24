// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_DateFormatter_Style_hash_set_dedup(_ r: Recorder) {
    let values: [DateFormatter.Style] = [.none, .short, .medium, .long, .full, .short, .full]
    r.record("count", Set(values).count)
    r.record("hashEqualForSameCase", values[1].hashValue == values[5].hashValue)
}
