// SPDX-License-Identifier: Apache-2.0
// Compile probe of NSMutableArray.init(contentsOfURL:): the declaration api-docs records.
import Foundation
import ProbeKit

func probe_Foundation_NSArray_compile_NSMutableArray_init_contentsOfURL(_ r: Recorder) {
    let f: (URL) -> NSMutableArray? = NSMutableArray.init(contentsOfURL:)
    _ = f
    r.record("compiled", true)
}
