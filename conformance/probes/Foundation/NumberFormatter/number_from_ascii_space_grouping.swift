// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_NumberFormatter_number_from_ascii_space_grouping(_ r: Recorder) {
    let f = NumberFormatter()
    f.locale = Locale(identifier: "fr_FR")
    f.numberStyle = .decimal
    f.isLenient = false
    let separator: String = f.groupingSeparator
    r.record("separatorIsAsciiSpace", separator == " ")
    r.record("localeSeparator", f.number(from: "98" + separator + "765,25")?.doubleValue)
    r.record("asciiSpace", f.number(from: "98 765,25")?.doubleValue)
}
