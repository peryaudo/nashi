// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_DateFormatter_Style_init_rawValue_round_trip(_ r: Recorder) {
    var kept: [Bool] = []
    for style in [DateFormatter.Style.none, .short, .medium, .long, .full] {
        kept.append(DateFormatter.Style(rawValue: style.rawValue) == style)
    }
    r.record("kept", kept)
}
