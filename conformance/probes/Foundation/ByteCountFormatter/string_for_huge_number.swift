// SPDX-License-Identifier: Apache-2.0
// U28: string(for:) of an NSNumber beyond Int64.
import Foundation
import ProbeKit

func probe_Foundation_ByteCountFormatter_string_for_huge_number(_ r: Recorder) {
    let f = ByteCountFormatter()
    f.countStyle = .decimal
    r.record("text", f.string(for: NSNumber(value: 1e20)))
}
