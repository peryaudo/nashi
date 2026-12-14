// SPDX-License-Identifier: Apache-2.0
// Compile probe: the conformances of ByteCountFormatter.CountStyle.
import Foundation
import ProbeKit

func probe_Foundation_ByteCountFormatter_compile_conformances_CountStyle(_ r: Recorder) {
    func bitwiseCopyable<T: BitwiseCopyable>(_ type: T.Type) -> Bool { true }
    func equatable<T: Equatable>(_ type: T.Type) -> Bool { true }
    func hashable<T: Hashable>(_ type: T.Type) -> Bool { true }
    func rawRepresentable<T: RawRepresentable>(_ type: T.Type) -> Bool where T.RawValue == Int { true }
    func sendable<T: Sendable>(_ type: T.Type) -> Bool { true }
    r.record("conforms", [bitwiseCopyable(ByteCountFormatter.CountStyle.self), equatable(ByteCountFormatter.CountStyle.self), hashable(ByteCountFormatter.CountStyle.self), rawRepresentable(ByteCountFormatter.CountStyle.self), sendable(ByteCountFormatter.CountStyle.self)])
}
