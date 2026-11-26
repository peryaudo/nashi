// SPDX-License-Identifier: Apache-2.0
// Identifiers made by init() all differ.
// The public set observes the same behavior with other inputs in identifier_init_unique_several.
import Combine
import ProbeKit

func probe_Combine_Protocols_identifier_init_unique_many(_ r: Recorder) {
    let identifiers = (0..<5).map { _ in CombineIdentifier() }
    var equalPairs = 0
    for i in identifiers.indices {
        for j in identifiers.indices where i < j && identifiers[i] == identifiers[j] {
            equalPairs += 1
        }
    }
    r.record("equalPairs", equalPairs)
}
