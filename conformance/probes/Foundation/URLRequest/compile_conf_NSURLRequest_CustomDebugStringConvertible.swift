// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_URLRequest_compile_conf_NSURLRequest_CustomDebugStringConvertible(_ r: Recorder) {
    func need<T: CustomDebugStringConvertible>(_: T.Type) {}
    need(NSURLRequest.self)
    r.record("compiled", true)
}
