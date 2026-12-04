// SPDX-License-Identifier: Apache-2.0
// Compile probe of NSDictionary.init(coder:), in another form than the public probe compile_NSDictionary_init_coder.
import Foundation
import ProbeKit

func probe_Foundation_NSDictionary_compile_NSDictionary_init_coder_other(_ r: Recorder) {
    let f: (NSCoder) -> NSDictionary? = { NSDictionary(coder: $0) }
    _ = f
    r.record("compiled", true)
}
