// SPDX-License-Identifier: Apache-2.0
// U27.
import Foundation
import ProbeKit

func probe_Foundation_TimeZone_name_style_init_raw_value(_ r: Recorder) {
    for raw in -1...7 {
        r.record("\(raw)", NSTimeZone.NameStyle(rawValue: raw)?.rawValue)
    }
}
