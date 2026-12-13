// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_DateComponentsFormatter_unitsStyle_raw_values(_ r: Recorder) {
    r.record("positional", DateComponentsFormatter.UnitsStyle.positional.rawValue)
    r.record("abbreviated", DateComponentsFormatter.UnitsStyle.abbreviated.rawValue)
    r.record("short", DateComponentsFormatter.UnitsStyle.short.rawValue)
    r.record("full", DateComponentsFormatter.UnitsStyle.full.rawValue)
    r.record("spellOut", DateComponentsFormatter.UnitsStyle.spellOut.rawValue)
    r.record("brief", DateComponentsFormatter.UnitsStyle.brief.rawValue)
}
