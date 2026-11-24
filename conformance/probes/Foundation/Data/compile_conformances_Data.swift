// SPDX-License-Identifier: Apache-2.0
// Compile probe: the protocols Data conforms to, with bytes as elements.
import Foundation
import ProbeKit

func probe_Foundation_Data_compile_conformances_Data(_ r: Recorder) {
    func need<T: RandomAccessCollection & MutableCollection & RangeReplaceableCollection & MutableDataProtocol & ContiguousBytes & Hashable & Codable & Sendable & CustomStringConvertible & CustomDebugStringConvertible & CustomReflectable & ReferenceConvertible>(_: T.Type) where T.Element == UInt8 {}
    need(Data.self)
    r.record("compiles", true)
}
