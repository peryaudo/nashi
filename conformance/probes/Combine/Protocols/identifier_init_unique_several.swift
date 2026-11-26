// SPDX-License-Identifier: Apache-2.0
// Several identifiers made by init() all differ.
import Combine
import ProbeKit

func probe_Combine_Protocols_identifier_init_unique_several(_ r: Recorder) {
    let identifiers = (0..<3).map { _ in CombineIdentifier() }
    var equalPairs = 0
    for i in identifiers.indices {
        for j in identifiers.indices where i < j && identifiers[i] == identifiers[j] {
            equalPairs += 1
        }
    }
    r.record("equalPairs", equalPairs)
}
