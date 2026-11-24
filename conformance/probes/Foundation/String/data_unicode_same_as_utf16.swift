// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_String_data_unicode_same_as_utf16(_ r: Recorder) {
    r.record("same", "xy\u{1F600}".data(using: .unicode) == "xy\u{1F600}".data(using: .utf16))
    r.record("rawValuesEqual", String.Encoding.unicode == String.Encoding.utf16)
}
