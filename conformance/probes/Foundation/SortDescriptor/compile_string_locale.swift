// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_SortDescriptor_compile_string_locale(_ r: Recorder) {
    let _: Locale? = String.Comparator(options: [], locale: nil).locale
    r.record("compiled", true)
}
