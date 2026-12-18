// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

private final class Observer: NSObject {
    var events: [[String: String]] = []

    private func show(_ value: Any?) -> String {
        guard let value else { return "<absent>" }
        if value is NSNull { return "<null>" }
        return value as? String ?? "<other>"
    }

    override func observeValue(forKeyPath keyPath: String?, of object: Any?,
                               change: [NSKeyValueChangeKey: Any]?, context: UnsafeMutableRawPointer?) {
        guard let p = object as? Progress else { return }
        events.append([
            "prior": String(change?[.notificationIsPriorKey] as? Bool ?? false),
            "old": show(change?[.oldKey]),
            "new": show(change?[.newKey]),
            "kind": p.kind?.rawValue ?? "<null>",
            "description": p.localizedDescription ?? "",
            "additionalDescription": p.localizedAdditionalDescription ?? ""
        ])
    }

    func record(_ key: String, in r: Recorder) {
        r.record(key, events)
        events.removeAll()
    }
}

func probe_Foundation_Progress_kvo_repeated_kind_descriptions(_ r: Recorder) {
    r.record("locale", Locale.current.identifier)
    r.record("languages", Bundle.main.preferredLocalizations)
    let p = Progress.discreteProgress(totalUnitCount: 100)
    p.completedUnitCount = 25
    p.fileOperationKind = .copying
    p.fileTotalCount = 3
    p.fileCompletedCount = 1

    let kind = Observer()
    let description = Observer()
    let additional = Observer()
    let observers = [("kind", kind), ("localizedDescription", description),
                     ("localizedAdditionalDescription", additional)]
    for (key, observer) in observers {
        p.addObserver(observer, forKeyPath: key, options: [.prior, .old, .new], context: nil)
    }
    r.record("initial", [p.localizedDescription ?? "", p.localizedAdditionalDescription ?? ""])
    let assignments: [(String, ProgressKind?)] = [
        ("first", .file), ("same", .file), ("removed", nil), ("sameNil", nil)
    ]
    for (stage, value) in assignments {
        p.kind = value
        for (key, observer) in observers {
            observer.record(stage + "_" + key, in: r)
        }
        r.record(stage + "_kindValue", p.kind?.rawValue)
        r.record(stage + "_descriptions", [p.localizedDescription ?? "", p.localizedAdditionalDescription ?? ""])
    }
    for (key, observer) in observers {
        p.removeObserver(observer, forKeyPath: key)
    }
}
