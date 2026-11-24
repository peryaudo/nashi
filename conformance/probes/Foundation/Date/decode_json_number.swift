// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_Date_decode_json_number(_ r: Recorder) {
    let dates = try? JSONDecoder().decode([Date].self, from: Data("[3600.25]".utf8))
    r.record("sinceReference", dates?.first?.timeIntervalSinceReferenceDate)
    r.record("since1970", dates?.first?.timeIntervalSince1970)
}
