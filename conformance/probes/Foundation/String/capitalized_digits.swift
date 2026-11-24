// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_String_capitalized_digits(_ r: Recorder) {
    r.record("leadingDigit", "3rd place".capitalized)
    r.record("innerDigit", "a1b c2D".capitalized)
}
