// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_Locale_compile_NSLocale_Key_equal(_ r: Recorder) {
    let equal: (NSLocale.Key, NSLocale.Key) -> Bool = (==)
    _ = equal
    r.record("compiled", true)
}
