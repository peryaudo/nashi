// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_String_caseInsensitiveCompare_sharp_s(_ r: Recorder) {
    r.record("value", "stra\u{DF}e".caseInsensitiveCompare("STRASSE").rawValue)
}
