// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_URLSession_delayedrequestdisposition_raw_values(_ r: Recorder) {
    typealias Value = URLSession.DelayedRequestDisposition
    r.record("cancel", Value.cancel.rawValue)
    r.record("continueLoading", Value.continueLoading.rawValue)
    r.record("useNewRequest", Value.useNewRequest.rawValue)
}
