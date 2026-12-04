// SPDX-License-Identifier: Apache-2.0
// Compile probe of NSError.init(coder:), in another form than the public probe compile_NSError_init_coder.
import Foundation
import ProbeKit

func probe_Foundation_NSCoding_compile_NSError_init_coder_other(_ r: Recorder) {
    let f: (NSCoder) -> NSObject? = NSError.init(coder:)
    _ = f
    r.record("compiled", true)
}
