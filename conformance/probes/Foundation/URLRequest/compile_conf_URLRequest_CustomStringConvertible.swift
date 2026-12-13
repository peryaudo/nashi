// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_URLRequest_compile_conf_URLRequest_CustomStringConvertible(_ r: Recorder) {
    func need<T: CustomStringConvertible>(_: T.Type) {}
    need(URLRequest.self)
    r.record("compiled", true)
}
