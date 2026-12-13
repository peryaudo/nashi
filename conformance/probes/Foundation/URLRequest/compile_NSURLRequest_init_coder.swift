// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_URLRequest_compile_NSURLRequest_init_coder(_ r: Recorder) {
    let f: (NSCoder) -> NSURLRequest? = { NSURLRequest(coder: $0) }
    _ = f
    r.record("compiled", true)
}
