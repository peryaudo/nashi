// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_Locale_compile_NSLocale_variantCode(_ r: Recorder) {
    let p0: KeyPath<NSLocale, String?> = \NSLocale.variantCode; _ = p0
    r.record("compiled", true)
}
