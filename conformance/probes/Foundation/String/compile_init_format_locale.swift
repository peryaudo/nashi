// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_String_compile_init_format_locale(_ r: Recorder) {
    let reference: (String, Locale?, any CVarArg...) -> String = String.init(format:locale:_:)
    _ = reference

    r.record("compiled", true)
}
