// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_Date_compile_conformances_combined(_ r: Recorder) {
    func require<T: Comparable & Hashable & Codable & Sendable & Strideable & CustomStringConvertible & CustomDebugStringConvertible & CustomReflectable & ReferenceConvertible>(_ type: T.Type) -> Bool { true }
    r.record("conforms", require(Date.self))
}
