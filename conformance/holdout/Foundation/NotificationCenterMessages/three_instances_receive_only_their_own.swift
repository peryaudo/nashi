// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

private final class Tally: @unchecked Sendable {
    private let lock = NSLock()
    private var hits: [String: [Int]] = [:]
    func add(_ key: String, _ value: Int = 0) {
        lock.lock(); defer { lock.unlock() }
        hits[key, default: []].append(value)
    }
    func count(_ key: String) -> Int { list(key).count }
    func list(_ key: String) -> [Int] {
        lock.lock(); defer { lock.unlock() }
        return hits[key] ?? []
    }
    func sorted(_ key: String) -> [Int] { list(key).sorted() }
}

private final class Box: @unchecked Sendable {}

@available(iOS 26.0, *)
private struct Note: NotificationCenter.AsyncMessage {
    typealias Subject = Box
    var value = 0
    static var name: Notification.Name { Notification.Name("probe.NCM.held.three") }
    nonisolated(unsafe) static var made = 0
    nonisolated(unsafe) static var notified = 0
    static func makeMessage(_ notification: Notification) -> Note? {
        made += 1
        return (notification.userInfo?["v"] as? Int).map { Note(value: $0) }
    }
    static func makeNotification(_ message: Note) -> Notification {
        notified += 1
        return Notification(name: name, object: nil, userInfo: ["v": message.value])
    }
}

@MainActor
func probe_Foundation_NotificationCenterMessages_three_instances_receive_only_their_own(_ r: Recorder) {
    if #available(iOS 26.0, *) {
        let center = NotificationCenter()
        let tally = Tally()
        let boxes = [Box(), Box(), Box()]
        Note.made = 0
        var tokens: [NotificationCenter.ObservationToken] = []
        for (index, box) in boxes.enumerated() {
            tokens.append(center.addObserver(of: box, for: Note.self) { message async in
                tally.add("box\(index)", message.value)
            })
        }
        tokens.append(center.addObserver(for: Note.self) { message async in tally.add("every", message.value) })
        center.post(Note(value: 11), subject: boxes[2])
        center.post(Note(value: 12), subject: boxes[0])
        center.post(name: Note.name, object: boxes[1], userInfo: ["v": 13])
        center.post(name: Note.name, object: "text" as NSString, userInfo: ["v": 14])
        ProbeRunLoop.run(for: 0.3)
        for key in ["box0", "box1", "box2", "every"] { r.record(key, tally.sorted(key)) }
        for token in tokens { center.removeObserver(token) }
        withExtendedLifetime(boxes) {}
    }
}
