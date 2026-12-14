// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

private final class Observation<Value: Sendable>: @unchecked Sendable {
    private let condition = NSCondition()
    private var values: [Value] = []

    func append(_ value: Value) {
        condition.lock()
        values.append(value)
        condition.signal()
        condition.unlock()
    }

    func read() -> [Value] {
        condition.lock()
        defer { condition.unlock() }
        return values
    }

    func wait(for count: Int = 1, seconds: Double = 0.25) -> [Value] {
        condition.lock()
        defer { condition.unlock() }
        let deadline = Date(timeIntervalSinceNow: seconds)
        while values.count < count && condition.wait(until: deadline) {}
        return values
    }
}

func probe_Foundation_NSItemProvider_registered_handler_file(_ r: Recorder) {
    let fm = FileManager.default
    let url = fm.temporaryDirectory.appendingPathComponent("nashi-itemprovider-source.txt")
    defer { try? fm.removeItem(at: url) }
    try! Data([65, 66, 67]).write(to: url)
    let p = NSItemProvider()
    let handlers = Observation<Bool>()
    let callbacks = Observation<Bool>()
    p.registerFileRepresentation(forTypeIdentifier: "public.data", visibility: .all) { done in
        handlers.append(Thread.isMainThread)
        done(url, false, nil)
        return nil
    }
    r.record("calls_after_registration", handlers.read().count)
    for i in 1...2 {
        let count = handlers.read().count
        _ = p.loadFileRepresentation(forTypeIdentifier: "public.data") { _, _ in callbacks.append(true) }
        let immediate = Array(handlers.read().dropFirst(count))
        _ = ProbeRunLoop.run(until: { callbacks.read().count >= i }, timeout: 0.25)
        r.record("inline_on_main_\(i)", immediate.first == true)
        r.record("calls_after_load_\(i)", handlers.read().count)
    }
    r.record("on_main", handlers.read())
}
