// SPDX-License-Identifier: Apache-2.0
// Compile probe of NSArray.init(contentsOfURL:): the declaration api-docs records.
import Foundation
import ProbeKit

func probe_Foundation_NSArray_compile_NSArray_init_contentsOfURL(_ r: Recorder) {
    let f: (URL) -> NSArray? = NSArray.init(contentsOfURL:)
    _ = f
    r.record("compiled", true)
}
