// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_DateComponentsFormatter_compile_conformances_UnitsStyle(_ r: Recorder) {
    func need<T: BitwiseCopyable & Equatable & Hashable & RawRepresentable & Sendable & SendableMetatype>(_: T.Type) -> Bool where T.RawValue == Int { true }
    r.record("conforms", need(DateComponentsFormatter.UnitsStyle.self))
}
