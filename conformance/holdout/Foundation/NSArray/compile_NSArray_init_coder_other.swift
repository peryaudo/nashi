// SPDX-License-Identifier: Apache-2.0
// Compile probe of NSArray.init(coder:), in another form than the public probe compile_NSArray_init_coder.
import Foundation
import ProbeKit

func probe_Foundation_NSArray_compile_NSArray_init_coder_other(_ r: Recorder) {
    let f: (NSCoder) -> NSArray? = { NSArray(coder: $0) }
    _ = f
    r.record("compiled", true)
}
