// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_String_format_hex_octal(_ r: Recorder) {
    r.record("value", String(format: "%x %X %o %#x %#o", 255, 255, 8, 255, 8))
}
