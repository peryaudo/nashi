// SPDX-License-Identifier: Apache-2.0
// U-L2: every property after invalidate().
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

private final class Delegate_l2_reads_after_invalidate: NSObject, NSUserActivityDelegate, @unchecked Sendable {
    private let lock = NSLock()
    private var storedCalls: [String] = []
    private var storedMain: [Bool] = []
    private var storedActivities: [NSUserActivity] = []

    var calls: [String] { lock.lock(); defer { lock.unlock() }; return storedCalls }
    var onMain: [Bool] { lock.lock(); defer { lock.unlock() }; return storedMain }
    var activities: [NSUserActivity] { lock.lock(); defer { lock.unlock() }; return storedActivities }

    private func add(_ name: String, _ activity: NSUserActivity) {
        let main = Thread.isMainThread
        lock.lock()
        defer { lock.unlock() }
        storedCalls.append(name)
        storedMain.append(main)
        storedActivities.append(activity)
    }

    func userActivityWillSave(_ userActivity: NSUserActivity) {
        add("willSave", userActivity)
    }

    func userActivityWasContinued(_ userActivity: NSUserActivity) {
        add("wasContinued", userActivity)
    }

    func userActivity(_ userActivity: NSUserActivity, didReceive inputStream: InputStream, outputStream: OutputStream) {
        add("didReceive", userActivity)
    }
}

func probe_Foundation_NSUserActivity_l2_reads_after_invalidate(_ r: Recorder) {
    let a = NSUserActivity(activityType: "com.example.view")
    a.title = "t"
    a.userInfo = ["k": "v"]
    a.requiredUserInfoKeys = ["k"]
    a.keywords = ["w"]
    a.webpageURL = URL(string: "https://example.com/w")
    a.referrerURL = URL(string: "https://example.com/r")
    a.persistentIdentifier = "p"
    a.targetContentIdentifier = "c"
    a.expirationDate = Date(timeIntervalSince1970: 4_000_000_000)
    a.isEligibleForSearch = true
    a.needsSave = true
    let d = Delegate_l2_reads_after_invalidate()
    a.delegate = d
    a.invalidate()
    r.record("type", a.activityType)
    r.record("title", a.title)
    r.record("user_info", keyList(a.userInfo))
    r.record("required", a.requiredUserInfoKeys.map { $0.sorted() })
    r.record("keywords", a.keywords.sorted())
    r.record("webpage", a.webpageURL?.absoluteString)
    r.record("referrer", a.referrerURL?.absoluteString)
    r.record("persistent", a.persistentIdentifier)
    r.record("target", a.targetContentIdentifier)
    r.record("expiration", a.expirationDate?.timeIntervalSince1970)
    r.record("delegate_kept", a.delegate === d)
    r.record("needs_save", a.needsSave)
    r.record("handoff", a.isEligibleForHandoff)
    r.record("search", a.isEligibleForSearch)
    r.record("public_indexing", a.isEligibleForPublicIndexing)
    r.record("prediction", a.isEligibleForPrediction)
    r.record("streams", a.supportsContinuationStreams)
}
