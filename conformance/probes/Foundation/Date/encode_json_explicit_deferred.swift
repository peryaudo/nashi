// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_Date_encode_json_explicit_deferred(_ r: Recorder) {
    let date = Date(timeIntervalSinceReferenceDate: 613917296.5)
    let plain = JSONEncoder()
    let deferred = JSONEncoder()
    deferred.dateEncodingStrategy = .deferredToDate
    let plainText = (try? plain.encode([date])).flatMap { String(data: $0, encoding: .utf8) }
    let deferredText = (try? deferred.encode([date])).flatMap { String(data: $0, encoding: .utf8) }
    r.record("deferred", deferredText)
    r.record("sameAsDefault", plainText == deferredText)
}
