// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_ISO8601DateFormatter_compile_conforms_CustomStringConvertible(_ r: Recorder) {
    func need<T: CustomStringConvertible>(_: T.Type) -> Bool { true }
    r.record("conforms", need(ISO8601DateFormatter.self))
}
