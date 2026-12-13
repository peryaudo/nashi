// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_URLRequest_compile_conf_Attribution_Equatable(_ r: Recorder) {
    func need<T: Equatable>(_: T.Type) {}
    need(NSURLRequest.Attribution.self)
    r.record("compiled", true)
}
