// SPDX-License-Identifier: Apache-2.0
// outputFormatting returns what was assigned.
import Foundation
import ProbeKit

func probe_Foundation_JSONEncoder_formatting_set_and_read_back(_ r: Recorder) {
    let e = JSONEncoder()
    e.outputFormatting = [.sortedKeys, .withoutEscapingSlashes]
    r.record("equal", e.outputFormatting == [.sortedKeys, .withoutEscapingSlashes])
    r.record("hasPretty", e.outputFormatting.contains(.prettyPrinted))
}
