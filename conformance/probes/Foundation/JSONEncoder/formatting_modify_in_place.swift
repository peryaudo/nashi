// SPDX-License-Identifier: Apache-2.0
// outputFormatting can be changed in place through the set operations.
import Foundation
import ProbeKit

func probe_Foundation_JSONEncoder_formatting_modify_in_place(_ r: Recorder) {
    let e = JSONEncoder()
    e.outputFormatting.insert(.prettyPrinted)
    e.outputFormatting.formUnion(.sortedKeys)
    e.outputFormatting.remove(.prettyPrinted)
    r.record("isSortedOnly", e.outputFormatting == .sortedKeys)
}
