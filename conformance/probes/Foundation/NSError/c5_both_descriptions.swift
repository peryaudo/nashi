// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

enum PE_c5_both_descriptions_E: CustomNSError, LocalizedError {
    case a
    var errorUserInfo: [String: Any] { [NSLocalizedDescriptionKey: "FROM-USERINFO"] }
    var errorDescription: String? { "FROM-PROTOCOL" }
}

func probe_Foundation_NSError_c5_both_descriptions(_ r: Recorder) {
    let n = PE_c5_both_descriptions_E.a as NSError
    r.record("userInfo_value", n.userInfo[NSLocalizedDescriptionKey] as? String ?? "<absent>")
    r.record("localizedDescription", n.localizedDescription)
}
