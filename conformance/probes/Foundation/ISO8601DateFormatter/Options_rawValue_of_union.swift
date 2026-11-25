// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_ISO8601DateFormatter_Options_rawValue_of_union(_ r: Recorder) {
    let first = ISO8601DateFormatter.Options.withYear
    let second = ISO8601DateFormatter.Options.withTime
    let both: ISO8601DateFormatter.Options = [first, second]
    r.record("rawValueIsBitwiseOr", both.rawValue == first.rawValue | second.rawValue)
    r.record("unionEqualsLiteral", first.union(second) == both)
}
