// SPDX-License-Identifier: Apache-2.0
// Compile probe of NSArray.pathsMatchingExtensions(_:): the declaration api-docs records.
import Foundation
import ProbeKit

func probe_Foundation_NSArray_compile_NSArray_pathsMatchingExtensions(_ r: Recorder) {
    let f: (NSArray, [String]) -> [String] = { $0.pathsMatchingExtensions($1) }
    _ = f
    r.record("compiled", true)
}
