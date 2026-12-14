// SPDX-License-Identifier: Apache-2.0
// U28: string(for:) of objects that are not numbers or measurements.
import Foundation
import ProbeKit

func probe_Foundation_ByteCountFormatter_string_for_other_objects(_ r: Recorder) {
    let f = ByteCountFormatter()
    f.countStyle = .decimal
    r.record("string", f.string(for: "1500"))
    r.record("nil", f.string(for: nil))
    r.record("date", f.string(for: NSDate(timeIntervalSinceReferenceDate: 0)))
    r.record("array", f.string(for: [1500]))
}
