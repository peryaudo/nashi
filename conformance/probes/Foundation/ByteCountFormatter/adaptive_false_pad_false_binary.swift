// SPDX-License-Identifier: Apache-2.0
// U14: isAdaptive false, zeroPadsFractionDigits false, binary.
import Foundation
import ProbeKit

func probe_Foundation_ByteCountFormatter_adaptive_false_pad_false_binary(_ r: Recorder) {
    let f = ByteCountFormatter()
    f.countStyle = .binary
    f.isAdaptive = false
    f.zeroPadsFractionDigits = false
    let textCounts: [Int64] = [1024, 1536, 1_048_576, 12_582_912, 129_454_080, 1_073_741_824, 1_288_490_189, 1_099_511_627_776]
    r.record("text", textCounts.map { f.string(fromByteCount: $0) })
}
