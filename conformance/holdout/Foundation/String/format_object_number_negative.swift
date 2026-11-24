// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_String_format_object_number_negative(_ r: Recorder) {
    r.record("value", String(format: "(%@)", NSNumber(value: -7)))
}
