// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_URLSession_responsedisposition_raw_values(_ r: Recorder) {
    typealias Value = URLSession.ResponseDisposition
    r.record("allow", Value.allow.rawValue)
    r.record("becomeDownload", Value.becomeDownload.rawValue)
    r.record("becomeStream", Value.becomeStream.rawValue)
    r.record("cancel", Value.cancel.rawValue)
}
