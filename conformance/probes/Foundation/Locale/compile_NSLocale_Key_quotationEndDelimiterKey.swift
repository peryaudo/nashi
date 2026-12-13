// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_Locale_compile_NSLocale_Key_quotationEndDelimiterKey(_ r: Recorder) {
    let v0: NSLocale.Key = NSLocale.Key.quotationEndDelimiterKey; _ = v0
    r.record("compiled", true)
}
