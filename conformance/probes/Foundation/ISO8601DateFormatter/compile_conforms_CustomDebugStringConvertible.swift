// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_ISO8601DateFormatter_compile_conforms_CustomDebugStringConvertible(_ r: Recorder) {
    func need<T: CustomDebugStringConvertible>(_: T.Type) -> Bool { true }
    r.record("conforms", need(ISO8601DateFormatter.self))
}
