// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_URLRequest_compile_conf_CachePolicy_RawRepresentable(_ r: Recorder) {
    func need<T: RawRepresentable>(_: T.Type) {}
    need(NSURLRequest.CachePolicy.self)
    r.record("compiled", true)
}
