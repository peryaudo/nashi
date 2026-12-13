// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_URLRequest_compile_InputStream_init_data(_ r: Recorder) {
    let make: (Data) -> InputStream = { InputStream(data: $0) }
    _ = make
    r.record("compiled", true)
}
