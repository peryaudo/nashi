// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_ISO8601DateFormatter_Options_insert_combined_option_over_one_part(_ r: Recorder) {
    var options: ISO8601DateFormatter.Options = [.withYear]
    let result = options.insert(.withFullDate)
    r.record("inserted", result.inserted)
    r.record("memberAfterInsertRawValueEqualsArgument", result.memberAfterInsert.rawValue == ISO8601DateFormatter.Options.withFullDate.rawValue)
    r.record("containsArgumentAfterwards", options.contains(.withFullDate))
}
