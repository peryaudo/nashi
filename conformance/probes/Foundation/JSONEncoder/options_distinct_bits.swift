// SPDX-License-Identifier: Apache-2.0
// Each option is one bit, and no two share a bit.
import Foundation
import ProbeKit

func probe_Foundation_JSONEncoder_options_distinct_bits(_ r: Recorder) {
    typealias F = JSONEncoder.OutputFormatting

    let all = [F.prettyPrinted, F.sortedKeys, F.withoutEscapingSlashes]
    r.record("bitCounts", all.map { $0.rawValue.nonzeroBitCount })
    r.record("unionBitCount", F(all).rawValue.nonzeroBitCount)
}
