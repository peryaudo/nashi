// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_Calendar_identifier_dictionary_key(_ r: Recorder) {
    let names: [Calendar.Identifier: String] = [.gregorian: "g", .japanese: "j", .hebrew: "h"]
    r.record("japanese", names[.japanese])
    r.record("missing", names[.chinese])
}
