// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

enum PE_c4_all_members_other_E: CustomNSError {
    case a
    static var errorDomain: String { "probe.NSError.c4_all_members_other" }
    var errorCode: Int { -77 }
    var errorUserInfo: [String: Any] { ["k": "w", "n": -4] }
}

func probe_Foundation_NSError_c4_all_members_other(_ r: Recorder) {
    let n = PE_c4_all_members_other_E.a as NSError
    r.record("domain_matches", n.domain == "probe.NSError.c4_all_members_other")
    r.record("code", n.code)
    r.record("keys", n.userInfo.keys.sorted())
    r.record("k", n.userInfo["k"] as? String ?? "<not a String>")
    r.record("n", n.userInfo["n"] as? Int ?? 0)
}
