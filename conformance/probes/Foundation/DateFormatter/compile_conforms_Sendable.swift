// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_DateFormatter_compile_conforms_Sendable(_ r: Recorder) {
    func need<T: Sendable>(_: T.Type) -> Bool { true }
    r.record("conforms", need(DateFormatter.self))
}
