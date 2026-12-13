// SPDX-License-Identifier: Apache-2.0
// Compile probe: the protocols named by the conformances.
import Foundation
import ProbeKit

func probe_Foundation_IndexPath_compile_conformances_IndexPath(_ r: Recorder) {
    func need<T: BidirectionalCollection & MutableCollection & RandomAccessCollection & Comparable & Hashable & Codable & Sendable & CustomStringConvertible & CustomDebugStringConvertible & CustomReflectable & ExpressibleByArrayLiteral & ReferenceConvertible>(_: T.Type) {}
    need(IndexPath.self)
    r.record("compiles", true)
}
