// SPDX-License-Identifier: Apache-2.0
// JSONEncoder is a class: a second reference sees a setting made through the first.
import Foundation
import ProbeKit

func probe_Foundation_JSONEncoder_init_reference_semantics(_ r: Recorder) {
    let a = JSONEncoder()
    let b = a
    b.outputFormatting = [.sortedKeys, .prettyPrinted]
    r.record("same", a === b)
    r.record("equalSetting", a.outputFormatting == b.outputFormatting)
    r.record("hasSorted", a.outputFormatting.contains(.sortedKeys))
}
