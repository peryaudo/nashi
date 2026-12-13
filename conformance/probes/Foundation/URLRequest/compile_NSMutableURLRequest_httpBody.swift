// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_URLRequest_compile_NSMutableURLRequest_httpBody(_ r: Recorder) {
    let k: ReferenceWritableKeyPath<NSMutableURLRequest, Data?> = \NSMutableURLRequest.httpBody
    _ = k
    r.record("compiled", true)
}
