// SPDX-License-Identifier: Apache-2.0
// Compile probe of NSNull.init(coder:): the declaration api-docs records.
import Foundation
import ProbeKit

func probe_Foundation_NSSet_compile_NSNull_init_coder(_ r: Recorder) {
    let f: (NSCoder) -> NSNull? = NSNull.init(coder:)
    _ = f
    r.record("compiled", true)
}
