// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_URLRequest_compile_NetworkServiceType_voip(_ r: Recorder) {
    let v: NSURLRequest.NetworkServiceType = .voip
    _ = v
    r.record("compiled", true)
}
