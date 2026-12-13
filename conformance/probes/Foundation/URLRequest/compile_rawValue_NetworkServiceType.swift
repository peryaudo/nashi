// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_URLRequest_compile_rawValue_NetworkServiceType(_ r: Recorder) {
    let f: (NSURLRequest.NetworkServiceType) -> UInt = { $0.rawValue }
    _ = f
    r.record("compiled", true)
}
