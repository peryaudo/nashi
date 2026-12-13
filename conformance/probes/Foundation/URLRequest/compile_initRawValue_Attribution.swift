// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_URLRequest_compile_initRawValue_Attribution(_ r: Recorder) {
    let f: (UInt) -> NSURLRequest.Attribution? = { NSURLRequest.Attribution(rawValue: $0) }
    _ = f
    r.record("compiled", true)
}
