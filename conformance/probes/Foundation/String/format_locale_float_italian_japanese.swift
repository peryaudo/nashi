// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_String_format_locale_float_italian_japanese(_ r: Recorder) {
    r.record("italian", String(format: "%.3f", locale: Locale(identifier: "it_IT"), 1234567.0625))
    r.record("japanese", String(format: "%.3f", locale: Locale(identifier: "ja_JP"), 1234567.0625))
}
