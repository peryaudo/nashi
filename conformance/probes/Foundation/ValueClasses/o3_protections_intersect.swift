// SPDX-License-Identifier: Apache-2.0
// O3: whether pairs of protection constants intersect.
import Foundation
import ProbeKit

func probe_Foundation_ValueClasses_o3_protections_intersect(_ r: Recorder) {
    let a: [NSData.WritingOptions] = [.noFileProtection, .completeFileProtection, .completeFileProtectionUnlessOpen, .completeFileProtectionUntilFirstUserAuthentication]
    var pairs: [Bool] = []
    for i in a.indices {
        for j in a.indices where j > i { pairs.append(!a[i].isDisjoint(with: a[j])) }
    }
    r.record("intersect_pairs", pairs)
}
