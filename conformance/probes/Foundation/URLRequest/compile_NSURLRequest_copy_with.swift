// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_URLRequest_compile_NSURLRequest_copy_with(_ r: Recorder) {
    let f: (NSURLRequest) -> Any = { $0.copy(with: nil) }
    _ = f
    r.record("compiled", true)
}
