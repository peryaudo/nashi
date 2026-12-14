// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_HTTPCookie_compile_conforms_HTTPCookie_NSObjectProtocol(_ r: Recorder) {
    func check<T: NSObjectProtocol>(_: T.Type) {}
    check(HTTPCookie.self)
    r.record("compiled", true)
}
