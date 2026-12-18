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
        guard let progress = object as? Progress else { return }
        events.append([
            "prior": String(change?[.notificationIsPriorKey] as? Bool ?? false),
            "old": show(change?[.oldKey]),
            "new": show(change?[.newKey]),
            "description": progress.localizedDescription ?? "",
            "additionalDescription": progress.localizedAdditionalDescription ?? ""
        ])
    }

    func record(_ key: String, in r: Recorder) {
        r.record(key, events)
        events.removeAll()
    }
}

func probe_Foundation_Progress_description_repeated_user_info_operation(_ r: Recorder) {
    r.record("locale", Locale.current.identifier)
    r.record("languages", Bundle.main.preferredLocalizations)
    let p = Progress.discreteProgress(totalUnitCount: 100)
    p.kind = .file
    p.completedUnitCount = 25
    p.fileTotalCount = 3
    let main = Observer()
    let additional = Observer()
    p.addObserver(main, forKeyPath: "localizedDescription", options: [.prior, .old, .new], context: nil)
    p.addObserver(additional, forKeyPath: "localizedAdditionalDescription", options: [.prior, .old, .new], context: nil)
    r.record("initialDescriptions", [p.localizedDescription ?? "", p.localizedAdditionalDescription ?? ""])

    func record(_ stage: String) {
        main.record(stage + "_main", in: r)
        additional.record(stage + "_additional", in: r)
        r.record(stage + "_descriptions", [p.localizedDescription ?? "", p.localizedAdditionalDescription ?? ""])
        r.record(stage + "_value", p.fileOperationKind?.rawValue)
    }

    p.setUserInfoObject(Progress.FileOperationKind.downloading.rawValue, forKey: .fileOperationKindKey)
    record("first")
    p.setUserInfoObject(Progress.FileOperationKind.downloading.rawValue, forKey: .fileOperationKindKey)
    record("same")
    p.setUserInfoObject(nil, forKey: .fileOperationKindKey)
    record("removed")
    p.setUserInfoObject(nil, forKey: .fileOperationKindKey)
    record("sameNil")
    p.removeObserver(main, forKeyPath: "localizedDescription")
    p.removeObserver(additional, forKeyPath: "localizedAdditionalDescription")
}
