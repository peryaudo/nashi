// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_DateFormatter_Style_dictionary_key(_ r: Recorder) {
    let names: [DateFormatter.Style: String] = [.none: "none", .full: "full", .medium: "medium"]
    r.record("full", names[.full])
    r.record("short", names[.short])
    r.record("count", names.count)
}
