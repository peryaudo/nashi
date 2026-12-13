// SPDX-License-Identifier: Apache-2.0
// Compile probe: NSUUID.init?(coder:) is failable and labeled.
import Foundation
import ProbeKit

func probe_Foundation_UUID_compile_NSUUID_init_coder_label(_ r: Recorder) {
    let f: (NSCoder) -> NSUUID? = { NSUUID(coder: $0) }
    let g: (NSCoder) -> NSUUID? = NSUUID.init(coder:)
    _ = (f, g)
    r.record("compiles", true)
}
