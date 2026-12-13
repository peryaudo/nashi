// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_URLRequest_compile_NSURLRequest_encode_with(_ r: Recorder) {
    let f: (NSURLRequest, NSCoder) -> Void = { $0.encode(with: $1) }
    _ = f
    r.record("compiled", true)
}
