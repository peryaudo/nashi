// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_DateComponents_timezone_unknown_names_are_nil(_ r: Recorder) {
    for name in ["Nowhere/Land", "", "Asia/Tokyoo", "GMT+25", "UTC+9"] {
        r.record("id[" + name + "]", TimeZone(identifier: name)?.identifier)
        r.record("ns[" + name + "]", NSTimeZone(name: name)?.name)
    }
}
