// SPDX-License-Identifier: Apache-2.0
// U-D0: the defaults of a new activity of another type.
import Foundation
import ProbeKit

private func keyList(_ d: [AnyHashable: Any]?) -> [String]? {
    d.map { dictionary in
        dictionary.keys.map { key -> String in
            if let s = key.base as? String { return "string:" + s }
            if let i = key.base as? Int { return "int:\(i)" }
            return "other"
        }.sorted()
    }
}

func probe_Foundation_NSUserActivity_d0_defaults_other(_ r: Recorder) {
    let a = NSUserActivity(activityType: "org.sample.other")
    r.record("title", a.title)
    r.record("user_info", keyList(a.userInfo))
    r.record("required", a.requiredUserInfoKeys.map { $0.sorted() })
    r.record("webpage", a.webpageURL?.absoluteString)
    r.record("expiration", a.expirationDate?.timeIntervalSince1970)
    r.record("needs_save", a.needsSave)
    r.record("handoff", a.isEligibleForHandoff)
    r.record("search", a.isEligibleForSearch)
    r.record("public_indexing", a.isEligibleForPublicIndexing)
    r.record("prediction", a.isEligibleForPrediction)
    r.record("streams", a.supportsContinuationStreams)
}
