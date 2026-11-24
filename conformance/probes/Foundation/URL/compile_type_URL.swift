// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_URL_compile_type_URL(_ r: Recorder) {
    func need<T: Sendable>(_: T.Type) {}
    need(URL.self)
    r.record("compiled", true)
}
