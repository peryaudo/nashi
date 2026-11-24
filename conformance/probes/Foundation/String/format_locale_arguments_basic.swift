// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_String_format_locale_arguments_basic(_ r: Recorder) {
    r.record("value", String(format: "%d of %@", locale: nil, arguments: [2, "ten"]))
}
