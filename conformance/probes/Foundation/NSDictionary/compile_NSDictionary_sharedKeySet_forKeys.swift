// SPDX-License-Identifier: Apache-2.0
// Compile probe of NSDictionary.sharedKeySet(forKeys:): the declaration api-docs records.
import Foundation
import ProbeKit

func probe_Foundation_NSDictionary_compile_NSDictionary_sharedKeySet_forKeys(_ r: Recorder) {
    let f: ([any NSCopying]) -> Any = NSDictionary.sharedKeySet(forKeys:)
    _ = f
    r.record("compiled", true)
}
