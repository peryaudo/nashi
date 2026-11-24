// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_URL_compile_DirectoryHint_conformances(_ r: Recorder) {
    func need<T: Hashable & Sendable>(_: T.Type) {}
    need(URL.DirectoryHint.self)
    r.record("compiled", true)
}
