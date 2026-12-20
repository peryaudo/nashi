// SPDX-License-Identifier: Apache-2.0
import Foundation
import UIKit
import ProbeKit

@MainActor
func probe_UIKit_KeyboardNotifications_post_keyboardWillChangeFrameNotification(_ r: Recorder) {
    final class Log: @unchecked Sendable {
        var notes: [Notification] = []
    }
    let center = NotificationCenter()
    let names = [
        UIResponder.keyboardWillShowNotification,
        UIResponder.keyboardDidShowNotification,
        UIResponder.keyboardWillHideNotification,
        UIResponder.keyboardDidHideNotification,
        UIResponder.keyboardWillChangeFrameNotification,
        UIResponder.keyboardDidChangeFrameNotification,
    ]
    let keys = [
        UIResponder.keyboardFrameBeginUserInfoKey,
        UIResponder.keyboardFrameEndUserInfoKey,
        UIResponder.keyboardAnimationDurationUserInfoKey,
        UIResponder.keyboardAnimationCurveUserInfoKey,
        UIResponder.keyboardIsLocalUserInfoKey,
    ]
    let values = ["origin", "destination", "interval", "motion", "owner"]
    var info: [AnyHashable: Any] = [:]
    for (key, value) in zip(keys, values) {
        info[key] = value
    }
    let sender = NSObject()
    let logs = names.map { _ in Log() }
    let tokens = zip(names, logs).map { name, log in
        center.addObserver(forName: name, object: nil, queue: nil) { note in
            log.notes.append(note)
        }
    }
    defer { tokens.forEach { center.removeObserver($0) } }
    center.post(name: names[4], object: sender, userInfo: info)
    for (index, log) in logs.enumerated() {
        r.record("observer_" + String(index) + "_calls", log.notes.count)
        r.record("observer_" + String(index) + "_names", log.notes.map { $0.name.rawValue })
        r.record("observer_" + String(index) + "_sender", log.notes.map {
            ($0.object as? NSObject) === sender
        })
        r.record("observer_" + String(index) + "_info_count", log.notes.map {
            $0.userInfo?.count ?? 0
        })
        r.record("observer_" + String(index) + "_payload", log.notes.map { note in
            keys.map { note.userInfo?[$0] as? String ?? "<absent>" }
        })
    }
}
