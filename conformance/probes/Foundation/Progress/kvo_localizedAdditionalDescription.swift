// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

private final class Observer: NSObject {
    var events: [String] = []
    override func observeValue(forKeyPath keyPath: String?, of object: Any?, change: [NSKeyValueChangeKey: Any]?, context: UnsafeMutableRawPointer?) {
        let old = change?[.oldKey]
        let new = change?[.newKey]
        func show(_ value: Any?) -> String {
            if let n = value as? NSNumber { return n.stringValue }
            if let s = value as? String { return s }
            if let d = value as? [String: Any] { return d.keys.sorted().joined(separator: ",") }
            if let u = value as? URL { return u.absoluteString }
            return value == nil ? "missing" : "null"
        }
        events.append(show(old) + "|" + show(new) + "|" + String(change?[.notificationIsPriorKey] as? Bool ?? false))
    }
}

func probe_Foundation_Progress_kvo_localizedAdditionalDescription(_ r: Recorder) {
    let p = Progress.discreteProgress(totalUnitCount: 10)
    let log = Observer()
    p.addObserver(log, forKeyPath: "localizedAdditionalDescription", options: [.old, .new, .prior], context: nil)
    p.completedUnitCount = 5
    p.totalUnitCount = 5
    p.completedUnitCount = 5
    p.setUserInfoObject("custom", forKey: ProgressUserInfoKey("custom"))
    p.kind = .file
    p.cancel()
    p.pause()
    p.resume()
    p.removeObserver(log, forKeyPath: "localizedAdditionalDescription")
    r.record("log", log.events)
}
