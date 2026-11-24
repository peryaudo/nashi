// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_String_format_locale_nil_float(_ r: Recorder) {
    r.record("value", String(format: "%.2f", locale: nil, 3.14159))
}
