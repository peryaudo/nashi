// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_URLRequest_compile_conf_NSURLRequest_NSObjectProtocol(_ r: Recorder) {
    func need<T: NSObjectProtocol>(_: T.Type) {}
    need(NSURLRequest.self)
    r.record("compiled", true)
}
