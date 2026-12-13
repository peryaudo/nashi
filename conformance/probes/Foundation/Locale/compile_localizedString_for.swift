// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_Locale_compile_localizedString_for(_ r: Recorder) {
    let f0: (Locale) -> (Calendar.Identifier) -> String? = Locale.localizedString(for:); _ = f0
    r.record("compiled", true)
}
