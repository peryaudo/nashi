// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_DateComponentsFormatter_compile_string_from_to(_ r: Recorder) {
    let method: (DateComponentsFormatter) -> (Date, Date) -> String? = DateComponentsFormatter.string(from:to:)
    _ = method
    r.record("compiled", true)
}
