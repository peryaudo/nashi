// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_URLRequest_compile_NSURLRequest_mutableCopy_with(_ r: Recorder) {
    let f: (NSURLRequest) -> Any = { $0.mutableCopy(with: nil) }
    _ = f
    r.record("compiled", true)
}
