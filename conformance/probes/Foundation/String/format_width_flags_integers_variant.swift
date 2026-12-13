// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_String_format_width_flags_integers_variant(_ r: Recorder) {
    r.record("value", String(format: "[%6ld][%-5d][%05d][%+d][% d][%x][%#o]", 77, 8, 42, 3, 4, 255, 8))
}
