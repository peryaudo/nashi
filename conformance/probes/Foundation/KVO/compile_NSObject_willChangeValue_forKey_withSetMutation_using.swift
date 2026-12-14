// SPDX-License-Identifier: Apache-2.0
// Compile probe of NSObject.willChangeValue(forKey:withSetMutation:using:): the declaration api-docs records.
import Foundation
import ProbeKit

func probe_Foundation_KVO_compile_NSObject_willChangeValue_forKey_withSetMutation_using(_ r: Recorder) {
    let f: (NSObject, String, NSKeyValueSetMutationKind, Set<AnyHashable>) -> Void = { $0.willChangeValue(forKey: $1, withSetMutation: $2, using: $3) }
    _ = f
    r.record("compiled", true)
}
