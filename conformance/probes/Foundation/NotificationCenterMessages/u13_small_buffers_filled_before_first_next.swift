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
private struct Am: NotificationCenter.AsyncMessage {
    typealias Subject = Box
    var value = 0
    static var name: Notification.Name { Notification.Name("probe.NCM.u13.small") }
}

private final class Held<Iterator>: @unchecked Sendable {
    let iterator: Iterator
    init(_ iterator: Iterator) { self.iterator = iterator }
}

@MainActor
func probe_Foundation_NotificationCenterMessages_u13_small_buffers_filled_before_first_next(_ r: Recorder) {
    if #available(iOS 26.0, *) {
        let tally = Tally()
        var consumers: [Task<Void, Never>] = []
        for size in [1, 2] {
            let center = NotificationCenter()
            let messages = center.messages(for: Am.self, bufferSize: size)
            let held = Held(messages.makeAsyncIterator())
            for value in 1...3 { center.post(Am(value: value)) }
            ProbeRunLoop.run(for: 0.1)
            consumers.append(Task.detached {
                var iterator = held.iterator
                while let message = await iterator.next(isolation: nil) { tally.add("size\(size)", message.value) }
                tally.add("ended")
                withExtendedLifetime(center) {}
            })
        }
        ProbeRunLoop.run(for: 0.2)
        for consumer in consumers { consumer.cancel() }
        r.record("ended", ProbeRunLoop.run(until: { tally.count("ended") == 2 }, timeout: 0.3))
        r.record("sizeOne", tally.list("size1"))
        r.record("sizeTwo", tally.list("size2"))
    }
}
