// SPDX-License-Identifier: Apache-2.0
// Compile probe of NSArray.init(contentsOfURL:error:): the declaration api-docs records.
import Foundation
import ProbeKit

func probe_Foundation_NSArray_compile_NSArray_init_contentsOfURL_error(_ r: Recorder) {
    let f: (URL) throws -> NSArray = { try NSArray(contentsOfURL: $0, error: ()) }
    _ = f
    r.record("compiled", true)
}
