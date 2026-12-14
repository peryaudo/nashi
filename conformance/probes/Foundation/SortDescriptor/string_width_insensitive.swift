// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_SortDescriptor_string_width_insensitive(_ r: Recorder) {
    let locale = Locale(identifier: "en_US_POSIX")
    let baseline = String.Comparator(options: [], locale: locale)
    let insensitive = String.Comparator(options: [.widthInsensitive], locale: locale)
    r.record("baseline", baseline.compare("Ａ", "A").rawValue)
    r.record("insensitive", insensitive.compare("Ａ", "A").rawValue)
}
