// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

enum PE_c4_all_members_E: CustomNSError {
    case a
    static var errorDomain: String { "probe.NSError.c4_all_members" }
    var errorCode: Int { 77 }
    var errorUserInfo: [String: Any] { ["k": "v", "n": 3] }
}

func probe_Foundation_NSError_c4_all_members(_ r: Recorder) {
    let n = PE_c4_all_members_E.a as NSError
    r.record("domain_matches", n.domain == "probe.NSError.c4_all_members")
    r.record("code", n.code)
    r.record("keys", n.userInfo.keys.sorted())
    r.record("k", n.userInfo["k"] as? String ?? "<not a String>")
    r.record("n", n.userInfo["n"] as? Int ?? 0)
}
