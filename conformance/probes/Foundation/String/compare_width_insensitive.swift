// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_String_compare_width_insensitive(_ r: Recorder) {
    r.record("standard", "\u{FF21}\u{FF11}".compare("A1").rawValue)
    r.record("insensitive", "\u{FF21}\u{FF11}".compare("A1", options: .widthInsensitive).rawValue)
}
