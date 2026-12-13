// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_URLRequest_compile_conf_NetworkServiceType_Hashable(_ r: Recorder) {
    func need<T: Hashable>(_: T.Type) {}
    need(NSURLRequest.NetworkServiceType.self)
    r.record("compiled", true)
}
