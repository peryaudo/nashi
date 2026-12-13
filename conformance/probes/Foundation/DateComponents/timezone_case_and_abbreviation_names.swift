// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_DateComponents_timezone_case_and_abbreviation_names(_ r: Recorder) {
    for name in ["asia/tokyo", "ASIA/TOKYO", "utc", "gmt", "PST", "JST", "GMT+9", "GMT+0900"] {
        r.record("id[" + name + "]", TimeZone(identifier: name)?.identifier)
    }
    r.record("abbrevPST", TimeZone(abbreviation: "PST")?.identifier)
    r.record("abbrevJST", TimeZone(abbreviation: "JST")?.identifier)
    r.record("abbrevBogus", TimeZone(abbreviation: "ZZZ")?.identifier)
}
