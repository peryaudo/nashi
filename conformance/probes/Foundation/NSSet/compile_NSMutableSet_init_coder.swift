// SPDX-License-Identifier: Apache-2.0
// Compile probe of NSMutableSet.init(coder:): the declaration api-docs records.
import Foundation
import ProbeKit

func probe_Foundation_NSSet_compile_NSMutableSet_init_coder(_ r: Recorder) {
    let f: (NSCoder) -> NSMutableSet? = NSMutableSet.init(coder:)
    _ = f
    r.record("compiled", true)
}
