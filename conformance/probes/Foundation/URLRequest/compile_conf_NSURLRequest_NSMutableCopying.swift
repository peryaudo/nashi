// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_URLRequest_compile_conf_NSURLRequest_NSMutableCopying(_ r: Recorder) {
    func need<T: NSMutableCopying>(_: T.Type) {}
    need(NSURLRequest.self)
    r.record("compiled", true)
}
