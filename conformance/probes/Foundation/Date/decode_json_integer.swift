// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_Date_decode_json_integer(_ r: Recorder) {
    let dates = try? JSONDecoder().decode([Date].self, from: Data("[978307200]".utf8))
    r.record("sinceReference", dates?.first?.timeIntervalSinceReferenceDate)
    r.record("isReferenceDate", dates?.first == Date(timeIntervalSinceReferenceDate: 0))
    r.record("isTwiceTheOffset", dates?.first == Date(timeIntervalSince1970: 2 * 978307200))
}
