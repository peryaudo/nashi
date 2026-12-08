// SPDX-License-Identifier: Apache-2.0
// Compile probe: the protocols IndexSet conforms to, apart from ReferenceConvertible.
import Foundation
import ProbeKit

func probe_Foundation_IndexSet_compile_conformances_IndexSet_unbridged(_ r: Recorder) {
    func need<T: SetAlgebra & BidirectionalCollection & Hashable & Codable & Sendable & CustomStringConvertible & CustomDebugStringConvertible & CustomReflectable & ExpressibleByArrayLiteral>(_: T.Type) {}
    need(IndexSet.self)
    r.record("compiles", true)
}
