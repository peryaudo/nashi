// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

enum PE_c5_both_descriptions_other_E: CustomNSError, LocalizedError {
    case a
    var errorUserInfo: [String: Any] { [NSLocalizedDescriptionKey: "U-TEXT", "own": 1] }
    var errorDescription: String? { "P-TEXT" }
}

func probe_Foundation_NSError_c5_both_descriptions_other(_ r: Recorder) {
    let n = PE_c5_both_descriptions_other_E.a as NSError
    r.record("userInfo_value", n.userInfo[NSLocalizedDescriptionKey] as? String ?? "<absent>")
    r.record("localizedDescription", n.localizedDescription)
}
