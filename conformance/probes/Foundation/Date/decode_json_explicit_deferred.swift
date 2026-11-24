// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_Date_decode_json_explicit_deferred(_ r: Recorder) {
    let decoder = JSONDecoder()
    decoder.dateDecodingStrategy = .deferredToDate
    let dates = try? decoder.decode([Date].self, from: Data("[42.5]".utf8))
    let plain = try? JSONDecoder().decode([Date].self, from: Data("[42.5]".utf8))
    r.record("sinceReference", dates?.first?.timeIntervalSinceReferenceDate)
    r.record("sameAsDefault", dates == plain)
}
