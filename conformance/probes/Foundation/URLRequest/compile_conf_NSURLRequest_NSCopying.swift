// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_URLRequest_compile_conf_NSURLRequest_NSCopying(_ r: Recorder) {
    func need<T: NSCopying>(_: T.Type) {}
    need(NSURLRequest.self)
    r.record("compiled", true)
}
