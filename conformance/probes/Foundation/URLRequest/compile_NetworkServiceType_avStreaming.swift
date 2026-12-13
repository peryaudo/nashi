// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_URLRequest_compile_NetworkServiceType_avStreaming(_ r: Recorder) {
    let v: NSURLRequest.NetworkServiceType = .avStreaming
    _ = v
    r.record("compiled", true)
}
