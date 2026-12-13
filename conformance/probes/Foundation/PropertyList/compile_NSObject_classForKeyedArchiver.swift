// SPDX-License-Identifier: Apache-2.0
// Compile probe of NSObject.classForKeyedArchiver: the declaration api-docs records.
import Foundation
import ProbeKit

func probe_Foundation_PropertyList_compile_NSObject_classForKeyedArchiver(_ r: Recorder) {
    let k: KeyPath<NSObject, AnyClass?> = \.classForKeyedArchiver
    _ = k
    r.record("compiled", true)
}
