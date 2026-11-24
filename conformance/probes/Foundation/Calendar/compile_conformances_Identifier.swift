// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_Calendar_compile_conformances_Identifier(_ r: Recorder) {
    func need<T: CustomDebugStringConvertible & Decodable & Encodable & Equatable & Hashable & Sendable>(_: T.Type) -> Bool { true }
    r.record("conforms", need(Calendar.Identifier.self))
}
