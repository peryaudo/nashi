// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_URLResponse_http_status_text_outside(_ r: Recorder) {
    let codes = [-1, 1000, 1001, Int.max, Int.min]
    r.record("texts", codes.map { HTTPURLResponse.localizedString(forStatusCode: $0) })
}
