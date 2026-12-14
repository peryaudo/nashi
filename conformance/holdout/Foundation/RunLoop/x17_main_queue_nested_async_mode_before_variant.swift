// SPDX-License-Identifier: Apache-2.0
import Dispatch
import Foundation
import ProbeKit

private final class CallbackLog: @unchecked Sendable {
    private let lock = NSLock()
    private var callbacks: [(label: Int, onMain: Bool)] = []
    private var finished = false

    var count: Int {
        lock.lock()
        defer { lock.unlock() }
        return callbacks.count
    }

    @discardableResult
    func append(_ label: Int) -> Bool {
        lock.lock()
        defer { lock.unlock() }
        guard !finished else { return false }
        callbacks.append((label, Thread.isMainThread))
        return true
    }

    func finish(into r: Recorder) {
        lock.lock()
        finished = true
        let observed = callbacks
        lock.unlock()

        r.record("order", observed.map { $0.label })
        r.record("onMainThread", observed.map { $0.onMain })
    }
}

func probe_Foundation_RunLoop_x17_main_queue_nested_async_mode_before_variant(_ r: Recorder) {
    let loop = RunLoop.main
    let keepAlive = Timer(fire: .distantFuture, interval: 0, repeats: false) { _ in }
    loop.add(keepAlive, forMode: .default)
    defer { keepAlive.invalidate() }

    let log = CallbackLog()
    DispatchQueue.main.async {
        guard log.append(7) else { return }
        DispatchQueue.main.async { log.append(9) }
    }
    DispatchQueue.main.async { log.append(3) }

    let deadline = Date(timeIntervalSinceNow: 0.35)
    while log.count < 3 {
        let now = Date()
        guard now < deadline else { break }
        _ = loop.run(mode: .default, before: min(deadline, now.addingTimeInterval(0.02)))
    }
    log.finish(into: r)
}
