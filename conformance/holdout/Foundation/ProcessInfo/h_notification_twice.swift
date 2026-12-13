// SPDX-License-Identifier: Apache-2.0
// Holdout: two posts of each name from the shared agent.
import Foundation
import ProbeKit

func probe_Foundation_ProcessInfo_h_notification_twice(_ r: Recorder) {
    final class Box: @unchecked Sendable { var names: [String] = [] }
    let box = Box()
    let center = NotificationCenter()
    let names = [ProcessInfo.thermalStateDidChangeNotification, Notification.Name.NSProcessInfoPowerStateDidChange]
    let tokens = names.map { name in center.addObserver(forName: name, object: nil, queue: nil) { note in box.names.append(note.name.rawValue) } }
    for name in names.reversed() + names { center.post(name: name, object: ProcessInfo.processInfo) }
    tokens.forEach { center.removeObserver($0) }
    r.record("names", box.names)
}
