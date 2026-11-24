// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_String_format_object_width(_ r: Recorder) {
    r.record("value", String(format: "[%6@][%-6@]", "ab", "cd"))
}
