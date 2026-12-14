// SPDX-License-Identifier: Apache-2.0
// U28: string(for:) of integral NSNumbers.
import Foundation
import ProbeKit

func probe_Foundation_ByteCountFormatter_string_for_integers(_ r: Recorder) {
    let f = ByteCountFormatter()
    f.countStyle = .decimal
    let values: [Int64] = [0, 1500, -1500, Int64.max]
    r.record("text", values.map { f.string(for: NSNumber(value: $0)) })
}
