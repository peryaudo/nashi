// SPDX-License-Identifier: Apache-2.0
// Compile probe of NSMutableArray.init(coder:): the declaration api-docs records.
import Foundation
import ProbeKit

func probe_Foundation_NSArray_compile_NSMutableArray_init_coder(_ r: Recorder) {
    let f: (NSCoder) -> NSMutableArray? = NSMutableArray.init(coder:)
    _ = f
    r.record("compiled", true)
}
