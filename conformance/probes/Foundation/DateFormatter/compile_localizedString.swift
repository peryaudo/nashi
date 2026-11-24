// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_DateFormatter_compile_localizedString(_ r: Recorder) {
    let method: (Date, DateFormatter.Style, DateFormatter.Style) -> String = DateFormatter.localizedString(from:dateStyle:timeStyle:)
    _ = method
    r.record("compiled", true)
}
