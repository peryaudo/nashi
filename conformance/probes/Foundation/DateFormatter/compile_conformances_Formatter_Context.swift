// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_DateFormatter_compile_conformances_Formatter_Context(_ r: Recorder) {
    func need<T: BitwiseCopyable & Equatable & Hashable & RawRepresentable & Sendable>(_: T.Type) -> Bool where T.RawValue == Int { true }
    r.record("conforms", need(Formatter.Context.self))
}
