// SPDX-License-Identifier: Apache-2.0
// Compile probe of NSArray.write(to:): the declaration api-docs records.
import Foundation
import ProbeKit

func probe_Foundation_NSArray_compile_NSArray_write_to(_ r: Recorder) {
    let f: (NSArray, URL) throws -> Void = { try $0.write(to: $1) }
    _ = f
    r.record("compiled", true)
}
