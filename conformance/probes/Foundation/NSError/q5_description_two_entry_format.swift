// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_NSError_q5_description_two_entry_format(_ r: Recorder) {
    let domain = "probe.NSError.q5_description_two_entry_format"
    let debug = "DEBUGTEXT"
    let localized = "DESC"
    let error = NSError(domain: domain, code: 7, userInfo: [
        NSDebugDescriptionErrorKey: debug,
        NSLocalizedDescriptionKey: localized,
    ])
    let prefix = "Error Domain=\(domain) Code=7 \"\(debug)\" UserInfo={"
    let debugEntry = "\(NSDebugDescriptionErrorKey)=\(debug)"
    let localizedEntry = "\(NSLocalizedDescriptionKey)=\(localized)"
    let forward = prefix + debugEntry + ", " + localizedEntry + "}"
    let reverse = prefix + localizedEntry + ", " + debugEntry + "}"
    let text = error.description
    r.record("matches_either_entry_order", text == forward || text == reverse)
}
