// SPDX-License-Identifier: Apache-2.0
// Compile probe of NSIndexSet.init(coder:): the declaration api-docs records.
import Foundation
import ProbeKit

func probe_Foundation_NSIndexSet_compile_NSIndexSet_init_coder(_ r: Recorder) {
    let f: (NSCoder) -> NSIndexSet? = { NSIndexSet(coder: $0) }
    _ = f
    r.record("compiled", true)
}
