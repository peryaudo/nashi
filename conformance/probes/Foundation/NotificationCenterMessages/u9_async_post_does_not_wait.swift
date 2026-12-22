// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

private final class Flags: @unchecked Sendable {
    private let lock = NSLock()
    private var values: [String: Bool] = [:]
    func set(_ key: String, _ value: Bool) {
        lock.lock(); defer { lock.unlock() }
        values[key] = value
    }
    func get(_ key: String) -> Bool {
        lock.lock(); defer { lock.unlock() }
        return values[key] ?? false
    }
}
private func isOnMainThread() -> Bool { Thread.isMainThread }

private final class Box: @unchecked Sendable {}

@available(iOS 26.0, *)
private struct Am: NotificationCenter.AsyncMessage {
    typealias Subject = Box
    static var name: Notification.Name { Notification.Name("probe.NCM.u9") }
}

@MainActor
func probe_Foundation_NotificationCenterMessages_u9_async_post_does_not_wait(_ r: Recorder) {
    if #available(iOS 26.0, *) {
        let center = NotificationCenter()
        let flags = Flags()
        let token = center.addObserver(for: Am.self) { _ async in
            flags.set("onMain", isOnMainThread())
            var turns = 0
            while !flags.get("returned") && turns < 20_000 {
                turns += 1
                await Task.yield()
            }
            flags.set("sawReturn", flags.get("returned"))
            flags.set("finished", true)
        }
        let block = center.addObserver(forName: Am.name, object: nil, queue: nil) { _ in flags.set("block", true) }
        center.post(Am())
        let finishedAtReturn = flags.get("finished")
        let blockAtReturn = flags.get("block")
        flags.set("returned", true)
        let finished = ProbeRunLoop.run(until: { flags.get("finished") }, timeout: 0.5)
        r.record("finishedAtReturn", finishedAtReturn)
        r.record("blockAtReturn", blockAtReturn)
        r.record("finished", finished)
        r.record("sawReturn", flags.get("sawReturn"))
        r.record("onMainThread", flags.get("onMain"))
        center.removeObserver(token)
        center.removeObserver(block)
    }
}
