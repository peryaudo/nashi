// SPDX-License-Identifier: Apache-2.0
// Compile probe of NSArray.init(contentsOf:error:): the declaration api-docs records.
import Foundation
import ProbeKit

func probe_Foundation_NSArray_compile_NSArray_init_contentsOf_error(_ r: Recorder) {
    let f: (URL) throws -> NSArray = { try NSArray(contentsOf: $0, error: ()) }
    _ = f
    r.record("compiled", true)
}
