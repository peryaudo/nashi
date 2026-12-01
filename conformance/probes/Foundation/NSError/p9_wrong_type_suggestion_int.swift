// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_NSError_p9_wrong_type_suggestion_int(_ r: Recorder) {
    let e = NSError(domain: "probe.NSError.p9_wrong_type_suggestion_int", code: 9, userInfo: [NSLocalizedRecoverySuggestionErrorKey: 5])
    r.record("domain_matches", e.domain == "probe.NSError.p9_wrong_type_suggestion_int")
    r.record("userInfo_count", e.userInfo.count)
    let value = e.localizedRecoverySuggestion
    r.record("is_nil", value == nil)
}
