// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_URLRequest_compile_NetworkServiceType_responsiveData(_ r: Recorder) {
    let v: NSURLRequest.NetworkServiceType = .responsiveData
    _ = v
    r.record("compiled", true)
}
