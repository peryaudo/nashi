// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_Locale_compile_decimalSeparator(_ r: Recorder) {
    let p0: KeyPath<Locale, String?> = \Locale.decimalSeparator; _ = p0
    r.record("compiled", true)
}
