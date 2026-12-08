// SPDX-License-Identifier: Apache-2.0
// Compile probe of NSSet.init(coder:): the declaration api-docs records.
import Foundation
import ProbeKit

func probe_Foundation_NSSet_compile_NSSet_init_coder(_ r: Recorder) {
    let f: (NSCoder) -> NSSet? = NSSet.init(coder:)
    _ = f
    r.record("compiled", true)
}
