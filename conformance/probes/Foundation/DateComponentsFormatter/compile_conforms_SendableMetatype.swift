// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_DateComponentsFormatter_compile_conforms_SendableMetatype(_ r: Recorder) {
    func need<T: SendableMetatype>(_: T.Type) -> Bool { true }
    r.record("conforms", need(DateComponentsFormatter.self))
}
