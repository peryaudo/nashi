// SPDX-License-Identifier: Apache-2.0
// Compile probe of NSArray.firstObjectCommon(with:): the declaration api-docs records.
import Foundation
import ProbeKit

func probe_Foundation_NSArray_compile_NSArray_firstObjectCommon_with(_ r: Recorder) {
    let f: (NSArray, [Any]) -> Any? = { $0.firstObjectCommon(with: $1) }
    _ = f
    r.record("compiled", true)
}
