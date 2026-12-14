// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_URLResponse_http_status_text_2(_ r: Recorder) {
    // The oracle runs localized text probes with its configured en_US_POSIX locale.
    let codes = 200...299
    r.record("texts", codes.map { HTTPURLResponse.localizedString(forStatusCode: $0) })
}
