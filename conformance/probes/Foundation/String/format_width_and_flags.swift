// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_String_format_width_and_flags(_ r: Recorder) {
    r.record("value", String(format: "[%5d][%-5d][%05d][%+d][% d]", 42, 42, 42, 42, 42))
}
