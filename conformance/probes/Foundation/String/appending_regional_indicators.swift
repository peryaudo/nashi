// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_String_appending_regional_indicators(_ r: Recorder) {
    let joined = "\u{1F1EF}".appending("\u{1F1F5}")
    r.record("characterCount", joined.count)
    r.record("utf16Count", joined.utf16.count)
}
