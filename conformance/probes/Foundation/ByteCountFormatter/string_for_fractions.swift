// SPDX-License-Identifier: Apache-2.0
// U28: string(for:) of non-integral NSNumbers.
import Foundation
import ProbeKit

func probe_Foundation_ByteCountFormatter_string_for_fractions(_ r: Recorder) {
    let f = ByteCountFormatter()
    f.countStyle = .decimal
    let values: [Double] = [0.5, 1.5, -1.5, 999.9, 1500.7]
    r.record("text", values.map { f.string(for: NSNumber(value: $0)) })
}
