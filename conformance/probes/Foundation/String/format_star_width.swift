// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_String_format_star_width(_ r: Recorder) {
    r.record("value", String(format: "[%*d][%-*d]", Int32(6), Int32(42), Int32(4), Int32(7)))
}
