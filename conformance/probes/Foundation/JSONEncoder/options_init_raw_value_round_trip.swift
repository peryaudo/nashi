// SPDX-License-Identifier: Apache-2.0
// init(rawValue:) with the raw value of a union gives that union.
import Foundation
import ProbeKit

func probe_Foundation_JSONEncoder_options_init_raw_value_round_trip(_ r: Recorder) {
    typealias F = JSONEncoder.OutputFormatting

    let u: F = [.prettyPrinted, .withoutEscapingSlashes]
    let f = F(rawValue: u.rawValue)
    r.record("equal", f == u)
    r.record("hasPretty", f.contains(.prettyPrinted))
    r.record("hasSorted", f.contains(.sortedKeys))
}
