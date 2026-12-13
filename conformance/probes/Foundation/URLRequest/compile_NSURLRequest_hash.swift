// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_URLRequest_compile_NSURLRequest_hash(_ r: Recorder) {
    let f: (NSURLRequest) -> Int = { $0.hash }
    _ = f
    r.record("compiled", true)
}
