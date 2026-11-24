// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_Date_decode_json_negative(_ r: Recorder) {
    let dates = try? JSONDecoder().decode([Date].self, from: Data("[-86400.5, -0.0]".utf8))
    r.record("sinceReference", dates?.map { $0.timeIntervalSinceReferenceDate })
}
