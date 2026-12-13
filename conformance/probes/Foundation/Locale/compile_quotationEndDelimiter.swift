// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_Locale_compile_quotationEndDelimiter(_ r: Recorder) {
    let p0: KeyPath<Locale, String?> = \Locale.quotationEndDelimiter; _ = p0
    r.record("compiled", true)
}
