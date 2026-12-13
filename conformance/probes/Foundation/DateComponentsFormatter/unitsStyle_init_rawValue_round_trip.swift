// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_DateComponentsFormatter_unitsStyle_init_rawValue_round_trip(_ r: Recorder) {
    let styles: [DateComponentsFormatter.UnitsStyle] = [.positional, .abbreviated, .short, .full, .spellOut, .brief]
    r.record("roundTrip", styles.allSatisfy { DateComponentsFormatter.UnitsStyle(rawValue: $0.rawValue) == $0 })
    r.record("distinct", Set(styles).count)
}
