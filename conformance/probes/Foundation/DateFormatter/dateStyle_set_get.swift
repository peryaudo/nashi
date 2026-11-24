// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_DateFormatter_dateStyle_set_get(_ r: Recorder) {
    let f = DateFormatter()
    var seen: [UInt] = []
    for style in [DateFormatter.Style.short, .medium, .long, .full, .none] {
        f.dateStyle = style
        seen.append(f.dateStyle.rawValue)
    }
    r.record("rawValues", seen)
}
