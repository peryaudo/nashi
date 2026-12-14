// SPDX-License-Identifier: Apache-2.0
import Dispatch
import Foundation
import ProbeKit

func probe_Foundation_HTTPCookie_n_batch(_ r: Recorder) {
    typealias Log = [[String: Bool]]

    final class Deliveries: @unchecked Sendable {
        private let lock = NSLock()
        private var entries: Log = []
        private var result: (immediate: Log, settled: Log)?

        func append(_ notification: Notification, storage: HTTPCookieStorage) {
            lock.lock()
            defer { lock.unlock() }
            entries.append(["object_is_shared": notification.object as AnyObject? === storage,
                            "user_info_is_nil": notification.userInfo == nil])
        }

        func snapshot() -> Log {
            lock.lock()
            defer { lock.unlock() }
            return entries
        }

        func finish(immediate: Log) {
            lock.lock()
            defer { lock.unlock() }
            result = (immediate, entries)
        }

        func readResult() -> (immediate: Log, settled: Log)? {
            lock.lock()
            defer { lock.unlock() }
            return result
        }
    }

    let storage = HTTPCookieStorage.shared
    let initialPolicy = storage.cookieAcceptPolicy
    storage.cookieAcceptPolicy = .always
    defer { storage.cookieAcceptPolicy = initialPolicy }

    @Sendable func runBatch(_ label: String, spin: TimeInterval, deliveries: Deliveries) {
        let url = URL(string: "https://example.com/")!
        let prefix = "nashi_n_batch_" + label + "_"
        let cookies = ["a", "b", "c"].compactMap { suffix in
            HTTPCookie(properties: [.name: prefix + suffix, .value: "1", .domain: "example.com", .path: "/"])
        }
        guard cookies.count == 3 else { return }

        defer {
            for cookie in storage.cookies ?? [] where cookie.name.hasPrefix(prefix) {
                storage.deleteCookie(cookie)
            }
        }
        let center = NotificationCenter.default
        let token = center.addObserver(forName: .NSHTTPCookieManagerCookiesChanged, object: nil, queue: nil) {
            deliveries.append($0, storage: storage)
        }
        defer { center.removeObserver(token) }
        storage.setCookies(cookies, for: url, mainDocumentURL: url)
        let immediate = deliveries.snapshot()
        RunLoop.current.run(until: Date().addingTimeInterval(spin))
        deliveries.finish(immediate: immediate)
    }

    let entry = Deliveries()
    runBatch("entry", spin: 0.5, deliveries: entry)
    r.record("immediate", entry.readResult()?.immediate)
    r.record("after_run_loop", entry.readResult()?.settled)

    // Drain notifications from cleanup before the next observer is installed.
    RunLoop.current.run(until: Date().addingTimeInterval(0.05))
    let worker = Deliveries()
    let completed = DispatchGroup()
    completed.enter()
    Thread.detachNewThread {
        defer { completed.leave() }
        runBatch("worker", spin: 0.15, deliveries: worker)
    }
    let deadline = Date().addingTimeInterval(0.35)
    while completed.wait(timeout: .now()) == .timedOut && Date() < deadline {
        RunLoop.current.run(until: min(deadline, Date().addingTimeInterval(0.01)))
    }
    r.record("worker_immediate", worker.readResult()?.immediate)
    r.record("worker_after_run_loop", worker.readResult()?.settled)
}
