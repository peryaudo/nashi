// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_DateFormatter_timeStyle_set_get(_ r: Recorder) {
    let f = DateFormatter()
    var seen: [UInt] = []
    for style in [DateFormatter.Style.full, .long, .medium, .short, .none] {
        f.timeStyle = style
        seen.append(f.timeStyle.rawValue)
    }
    r.record("rawValues", seen)
}
