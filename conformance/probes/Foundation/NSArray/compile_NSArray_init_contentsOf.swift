// SPDX-License-Identifier: Apache-2.0
// Compile probe of NSArray.init(contentsOf:): the declaration api-docs records.
import Foundation
import ProbeKit

func probe_Foundation_NSArray_compile_NSArray_init_contentsOf(_ r: Recorder) {
    let f: (URL) -> NSArray? = NSArray.init(contentsOf:)
    _ = f
    r.record("compiled", true)
}
