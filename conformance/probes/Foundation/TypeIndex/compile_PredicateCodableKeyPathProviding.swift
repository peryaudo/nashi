// SPDX-License-Identifier: Apache-2.0
// Compile probe of PredicateCodableKeyPathProviding: the declaration api-docs records.
import Foundation
import ProbeKit

func probe_Foundation_TypeIndex_compile_PredicateCodableKeyPathProviding(_ r: Recorder) {
    func check<T: PredicateCodableKeyPathProviding>(_ type: T.Type) {}
    _ = check
    r.record("compiled", true)
}
