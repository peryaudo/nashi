// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_NSError_p9_wrong_type_help_int(_ r: Recorder) {
    let e = NSError(domain: "probe.NSError.p9_wrong_type_help_int", code: 9, userInfo: [NSHelpAnchorErrorKey: 5])
    r.record("domain_matches", e.domain == "probe.NSError.p9_wrong_type_help_int")
    r.record("userInfo_count", e.userInfo.count)
    let value = e.helpAnchor
    r.record("is_nil", value == nil)
}
