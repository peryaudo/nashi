// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

private final class Box: @unchecked Sendable {}

private final class Seen: @unchecked Sendable { var notes: [Notification] = [] }

@available(iOS 26.0, *)
private struct Plain: NotificationCenter.MainActorMessage {
    typealias Subject = Box
    @MainActor static func makeNotification(_ message: Plain) -> Notification {
        Notification(name: name, object: nil, userInfo: ["k": 1])
    }
}

@MainActor
func probe_Foundation_NotificationCenterMessages_u1_posted_custom_userinfo(_ r: Recorder) {
    if #available(iOS 26.0, *) {
        let center = NotificationCenter()
        let box = Box()
        let seen = Seen()
        let token = center.addObserver(forName: Plain.name, object: nil, queue: nil) { note in
            seen.notes.append(note)
        }
        center.post(Plain(), subject: box)
        r.record("count", seen.notes.count)
        for note in seen.notes {
            r.record("nameIsMessageName", note.name == Plain.name)
            r.record("objectIsSubject", (note.object as AnyObject?) === box)
            r.record("userInfoNil", note.userInfo == nil)
            r.record("userInfoCount", note.userInfo?.count)
            r.record("stringKey", note.userInfo?["k"] as? Int)
        }
        center.removeObserver(token)
    }
}
