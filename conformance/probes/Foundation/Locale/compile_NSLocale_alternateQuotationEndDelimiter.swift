// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_Locale_compile_NSLocale_alternateQuotationEndDelimiter(_ r: Recorder) {
    let p0: KeyPath<NSLocale, String> = \NSLocale.alternateQuotationEndDelimiter; _ = p0
    r.record("compiled", true)
}
