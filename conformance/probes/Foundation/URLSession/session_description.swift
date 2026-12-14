// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_URLSession_session_description(_ r: Recorder) {
    let session = URLSession(configuration: .ephemeral)
    defer { session.invalidateAndCancel() }
    r.record("initial", session.sessionDescription)
    session.sessionDescription = "offline fixture"
    r.record("assigned", session.sessionDescription)
    session.sessionDescription = nil
    r.record("cleared", session.sessionDescription)
}
