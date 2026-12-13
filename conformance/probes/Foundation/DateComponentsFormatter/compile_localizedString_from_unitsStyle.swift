// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_DateComponentsFormatter_compile_localizedString_from_unitsStyle(_ r: Recorder) {
    let method: (DateComponents, DateComponentsFormatter.UnitsStyle) -> String? = DateComponentsFormatter.localizedString(from:unitsStyle:)
    _ = method
    r.record("compiled", true)
}
