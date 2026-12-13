// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_DateComponentsFormatter_compile_conforms_CVarArg(_ r: Recorder) {
    func need<T: CVarArg>(_: T.Type) -> Bool { true }
    r.record("conforms", need(DateComponentsFormatter.self))
}
