// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_DateComponentsFormatter_compile_string_for(_ r: Recorder) {
    let method: (DateComponentsFormatter) -> (Any?) -> String? = DateComponentsFormatter.string(for:)
    _ = method
    r.record("compiled", true)
}
