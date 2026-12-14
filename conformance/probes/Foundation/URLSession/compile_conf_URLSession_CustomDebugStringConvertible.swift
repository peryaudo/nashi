// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_URLSession_compile_conf_URLSession_CustomDebugStringConvertible(_ r: Recorder) {
    func check<T: CustomDebugStringConvertible>(_: T.Type) {}
    check(URLSession.self)
    r.record("compiled", true)
}
