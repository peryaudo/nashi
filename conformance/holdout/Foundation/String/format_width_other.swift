// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_String_format_width_other(_ r: Recorder) {
    r.record("value", String(format: "[%8ld][%-3d][%03d]", 123456, 9, 5))
}
