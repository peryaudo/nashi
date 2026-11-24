// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_String_format_locale_arguments_nil_integers(_ r: Recorder) {
    r.record("value", String(format: "%04d-%02d", locale: nil, arguments: [2026, 3]))
}
