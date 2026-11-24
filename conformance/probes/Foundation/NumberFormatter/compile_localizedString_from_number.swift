// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_NumberFormatter_compile_localizedString_from_number(_ r: Recorder) {
    let localized: (NSNumber, NumberFormatter.Style) -> String = NumberFormatter.localizedString(from:number:)
    _ = localized
    r.record("compiled", true)
}
