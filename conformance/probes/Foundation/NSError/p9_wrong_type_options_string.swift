// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_NSError_p9_wrong_type_options_string(_ r: Recorder) {
    let e = NSError(domain: "probe.NSError.p9_wrong_type_options_string", code: 9, userInfo: [NSLocalizedRecoveryOptionsErrorKey: "Retry"])
    r.record("domain_matches", e.domain == "probe.NSError.p9_wrong_type_options_string")
    r.record("userInfo_count", e.userInfo.count)
    let value = e.localizedRecoveryOptions
    r.record("is_nil", value == nil)
}
