// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_String_format_precision_integer(_ r: Recorder) {
    r.record("value", String(format: "[%.3d][%8.3d][%.0d]", 7, 7, 0))
}
