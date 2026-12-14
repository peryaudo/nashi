// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_URLSession_compile_conf_URLSessionConfiguration_NSObjectProtocol(_ r: Recorder) {
    func check<T: NSObjectProtocol>(_: T.Type) {}
    check(URLSessionConfiguration.self)
    r.record("compiled", true)
}
