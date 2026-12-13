// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_URLRequest_compile_conf_NSMutableURLRequest_SendableMetatype(_ r: Recorder) {
    func need<T: SendableMetatype>(_: T.Type) {}
    need(NSMutableURLRequest.self)
    r.record("compiled", true)
}
