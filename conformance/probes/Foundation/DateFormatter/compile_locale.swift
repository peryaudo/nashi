// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_DateFormatter_compile_locale(_ r: Recorder) {
    let path: ReferenceWritableKeyPath<DateFormatter, Locale?> = \DateFormatter.locale
    _ = path
    r.record("compiled", true)
}
