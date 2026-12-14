// SPDX-License-Identifier: Apache-2.0
// Compile probe of NSObject.keyPathsForValuesAffectingValue(forKey:): the declaration api-docs records.
import Foundation
import ProbeKit

func probe_Foundation_KVO_compile_NSObject_keyPathsForValuesAffectingValue_forKey(_ r: Recorder) {
    let f: (String) -> Set<String> = { NSObject.keyPathsForValuesAffectingValue(forKey: $0) }
    _ = f
    r.record("compiled", true)
}
