// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_String_format_negative_hex(_ r: Recorder) {
    r.record("int32", String(format: "%x", Int32(-1)))
    r.record("long", String(format: "%lx", -1))
}
