// SPDX-License-Identifier: Apache-2.0
// string(fromByteCount:countStyle:), decimal style.
import Foundation
import ProbeKit

func probe_Foundation_ByteCountFormatter_class_method_decimal(_ r: Recorder) {
    let counts: [Int64] = [0, 1, 1000, 1024, 1_500_000, -2048, 5_368_709_120]
    r.record("text", counts.map { ByteCountFormatter.string(fromByteCount: $0, countStyle: .decimal) })
}
