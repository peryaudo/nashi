// SPDX-License-Identifier: Apache-2.0
// U27: hashing and round trips.
import Foundation
import ProbeKit

func probe_Foundation_TimeZone_name_style_equality_and_hash(_ r: Recorder) {
    let styles: [TimeZone.NameStyle] = [.standard, .shortStandard, .standard, .generic, .generic]
    r.record("distinct", Set(styles).count)
    r.record("same", TimeZone.NameStyle.standard == NSTimeZone.NameStyle.standard)
    r.record("different", TimeZone.NameStyle.generic == NSTimeZone.NameStyle.shortGeneric)
    r.record("roundTrip", styles.allSatisfy { TimeZone.NameStyle(rawValue: $0.rawValue) == $0 })
}
