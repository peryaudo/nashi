// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

private final class Observer: NSObject {
    var events: [[String]] = []
    override func observeValue(forKeyPath keyPath: String?, of object: Any?, change: [NSKeyValueChangeKey: Any]?, context: UnsafeMutableRawPointer?) {
        let prior = change?[.notificationIsPriorKey] as? Bool ?? false
        let old = change?[.oldKey] as? String
        let new = change?[.newKey] as? String
        let p = object as? Progress
        events.append([String(prior), old ?? "<absent>", new ?? "<absent>", p?.localizedDescription ?? "", p?.localizedAdditionalDescription ?? ""])
    }
}

func probe_Foundation_Progress_description_notifications_operation(_ r: Recorder) {
    let p = Progress.discreteProgress(totalUnitCount: 100)
    p.kind = .file
    p.completedUnitCount = 25
    let main = Observer()
    let additional = Observer()
    p.addObserver(main, forKeyPath: "localizedDescription", options: [.prior, .old, .new], context: nil)
    p.addObserver(additional, forKeyPath: "localizedAdditionalDescription", options: [.prior, .old, .new], context: nil)
    r.record("before", [p.localizedDescription ?? "", p.localizedAdditionalDescription ?? ""])
    p.setUserInfoObject(Progress.FileOperationKind.downloading.rawValue, forKey: .fileOperationKindKey)
    r.record("set", [p.localizedDescription ?? "", p.localizedAdditionalDescription ?? ""])
    r.record("mainSet", main.events)
    r.record("additionalSet", additional.events)
    main.events.removeAll()
    additional.events.removeAll()
    p.setUserInfoObject(nil, forKey: .fileOperationKindKey)
    r.record("removed", [p.localizedDescription ?? "", p.localizedAdditionalDescription ?? ""])
    r.record("mainRemoved", main.events)
    r.record("additionalRemoved", additional.events)
    p.removeObserver(main, forKeyPath: "localizedDescription")
    p.removeObserver(additional, forKeyPath: "localizedAdditionalDescription")
    r.record("locale", Locale.current.identifier)
}
