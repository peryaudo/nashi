// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_URLRequest_compile_rawValue_CachePolicy(_ r: Recorder) {
    let f: (NSURLRequest.CachePolicy) -> UInt = { $0.rawValue }
    _ = f
    r.record("compiled", true)
}
