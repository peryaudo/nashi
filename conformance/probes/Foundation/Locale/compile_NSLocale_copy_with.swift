// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_Locale_compile_NSLocale_copy_with(_ r: Recorder) {
    let copy: (NSLocale, NSZone?) -> Any = { locale, zone in locale.copy(with: zone) }
    _ = copy
    r.record("compiled", true)
}
