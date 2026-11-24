// SPDX-License-Identifier: Apache-2.0
// A union contains its parts and nothing else.
import Foundation
import ProbeKit

func probe_Foundation_JSONEncoder_options_union_contains(_ r: Recorder) {
    typealias F = JSONEncoder.OutputFormatting

    let f = F.prettyPrinted.union(.sortedKeys)
    r.record("hasPretty", f.contains(.prettyPrinted))
    r.record("hasSorted", f.contains(.sortedKeys))
    r.record("hasSlashes", f.contains(.withoutEscapingSlashes))
    r.record("sumOfRawValues", f.rawValue == F.prettyPrinted.rawValue + F.sortedKeys.rawValue)
}
