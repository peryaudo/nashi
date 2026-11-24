// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_DateFormatter_compile_setLocalizedDateFormatFromTemplate(_ r: Recorder) {
    let method: (DateFormatter) -> (String) -> Void = DateFormatter.setLocalizedDateFormatFromTemplate(_:)
    _ = method
    r.record("compiled", true)
}
