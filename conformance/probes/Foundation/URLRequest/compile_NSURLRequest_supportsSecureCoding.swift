// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_URLRequest_compile_NSURLRequest_supportsSecureCoding(_ r: Recorder) {
    let b: () -> Bool = { NSURLRequest.supportsSecureCoding }
    _ = b
    r.record("compiled", true)
}
