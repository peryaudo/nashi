// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_DateComponents_compile_conformances_DateComponents(_ r: Recorder) {
    func need<T: CustomDebugStringConvertible & CustomReflectable & CustomStringConvertible & Decodable & Encodable & Equatable & Hashable & ReferenceConvertible & Sendable>(_: T.Type) -> Bool { true }
    r.record("conforms", need(DateComponents.self))
}
