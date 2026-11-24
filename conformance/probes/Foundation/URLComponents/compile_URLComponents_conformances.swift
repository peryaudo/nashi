// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_URLComponents_compile_URLComponents_conformances(_ r: Recorder) {
    func requires<T: Hashable & Sendable & CustomStringConvertible & CustomDebugStringConvertible & CustomReflectable & Codable>(_ type: T.Type) {}
    requires(URLComponents.self)
    r.record("compiled", true)
}
