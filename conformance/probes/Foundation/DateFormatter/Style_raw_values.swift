// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_DateFormatter_Style_raw_values(_ r: Recorder) {
    r.record("none", DateFormatter.Style.none.rawValue)
    r.record("short", DateFormatter.Style.short.rawValue)
    r.record("medium", DateFormatter.Style.medium.rawValue)
    r.record("long", DateFormatter.Style.long.rawValue)
    r.record("full", DateFormatter.Style.full.rawValue)
}
