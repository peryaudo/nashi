// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_String_canBeConverted_windows_1252(_ r: Recorder) {
    r.record("euro", "\u{20AC}".canBeConverted(to: .windowsCP1252))
    r.record("kana", "\u{3042}".canBeConverted(to: .windowsCP1252))
}
