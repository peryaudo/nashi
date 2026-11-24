// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_URL_compile_URL_conformances(_ r: Recorder) {
    func need<T: Hashable & Sendable & CustomStringConvertible & CustomDebugStringConvertible & Codable>(_: T.Type) {}
    need(URL.self)
    r.record("compiled", true)
}
