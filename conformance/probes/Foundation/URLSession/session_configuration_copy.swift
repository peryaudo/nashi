// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_URLSession_session_configuration_copy(_ r: Recorder) {
    let original = URLSessionConfiguration.ephemeral
    original.timeoutIntervalForRequest = 31
    let session = URLSession(configuration: original)
    defer { session.invalidateAndCancel() }
    let first = session.configuration
    let second = session.configuration
    original.timeoutIntervalForRequest = 11
    first.timeoutIntervalForRequest = 13
    r.record("sameAsOriginal", first === original)
    r.record("sameOnSecondRead", first === second)
    r.record("sessionTimeout", session.configuration.timeoutIntervalForRequest)
    r.record("originalTimeout", original.timeoutIntervalForRequest)
}
