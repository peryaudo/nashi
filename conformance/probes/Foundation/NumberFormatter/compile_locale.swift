// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_NumberFormatter_compile_locale(_ r: Recorder) {
    let path: ReferenceWritableKeyPath<NumberFormatter, Locale?> = \NumberFormatter.locale
    _ = path
    r.record("compiled", true)
}
