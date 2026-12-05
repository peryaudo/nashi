// SPDX-License-Identifier: Apache-2.0
// Compile probe of NSArray.init(coder:): the declaration api-docs records.
import Foundation
import ProbeKit

func probe_Foundation_NSArray_compile_NSArray_init_coder(_ r: Recorder) {
    let f: (NSCoder) -> NSArray? = NSArray.init(coder:)
    _ = f
    r.record("compiled", true)
}
