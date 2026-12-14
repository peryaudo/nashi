// SPDX-License-Identifier: Apache-2.0
// Compile probe: the conformances of ByteCountFormatter.Units.
import Foundation
import ProbeKit

func probe_Foundation_ByteCountFormatter_compile_conformances_Units(_ r: Recorder) {
    func bitwiseCopyable<T: BitwiseCopyable>(_ type: T.Type) -> Bool { true }
    func equatable<T: Equatable>(_ type: T.Type) -> Bool { true }
    func expressibleByArrayLiteral<T: ExpressibleByArrayLiteral>(_ type: T.Type) -> Bool { true }
    func optionSet<T: OptionSet>(_ type: T.Type) -> Bool { true }
    func rawRepresentable<T: RawRepresentable>(_ type: T.Type) -> Bool where T.RawValue == UInt { true }
    func sendable<T: Sendable>(_ type: T.Type) -> Bool { true }
    func setAlgebra<T: SetAlgebra>(_ type: T.Type) -> Bool { true }
    r.record("conforms", [bitwiseCopyable(ByteCountFormatter.Units.self), equatable(ByteCountFormatter.Units.self), expressibleByArrayLiteral(ByteCountFormatter.Units.self), optionSet(ByteCountFormatter.Units.self), rawRepresentable(ByteCountFormatter.Units.self), sendable(ByteCountFormatter.Units.self), setAlgebra(ByteCountFormatter.Units.self)])
}
