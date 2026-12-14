// SPDX-License-Identifier: Apache-2.0
// U47: the documented iOS raw-value mapping.
import Foundation
import ProbeKit

func probe_Foundation_FileManager_URLRelationship_raw_values(_ r: Recorder) {
    let values: [(String, FileManager.URLRelationship)] = [
        ("contains", .contains),
        ("same", .same),
        ("other", .other),
    ]
    for (name, value) in values {
        r.record(name, value.rawValue)
    }

    let maxRawValue = values.map { pair in pair.1.rawValue }.max()!
    let lowRawValue: Int = -1
    r.record("lowInputResult", FileManager.URLRelationship(rawValue: lowRawValue)?.rawValue)
    r.record("aboveMaximumResult", FileManager.URLRelationship(rawValue: maxRawValue + 1)?.rawValue)
}
