// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_ISO8601DateFormatter_compile_conforms_Hashable(_ r: Recorder) {
    func need<T: Hashable>(_: T.Type) -> Bool { true }
    r.record("conforms", need(ISO8601DateFormatter.self))
}
