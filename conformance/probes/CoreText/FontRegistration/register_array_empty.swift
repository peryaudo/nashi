// SPDX-License-Identifier: Apache-2.0
import CoreText
import CoreGraphics
import Foundation
import ProbeKit

func probe_CoreText_FontRegistration_register_array_empty(_ r: Recorder) {
    func describe(_ error: NSError) -> [String: Any] {
        var result: [String: Any] = [
            "domain": error.domain,
            "code": error.code,
            "keys": error.userInfo.keys.sorted()
        ]
        for (key, label) in [("NSLocalizedDescription", "description"), ("NSLocalizedFailureReason", "reason")] {
            if let text = error.userInfo[key] as? String {
                result[label] = text.split(separator: " ").map { $0.contains("/") ? "<path>" : String($0) }.joined(separator: " ")
            }
        }
        if let value = error.userInfo[kCTFontManagerErrorFontURLsKey as String] {
            if let elements = value as? [Any] {
                result["urls"] = elements.map { element -> String in
                    if let url = element as? URL { return url.lastPathComponent }
                    return "notURL"
                }
            } else {
                result["urls"] = "notArray"
            }
        }
        return result
    }
    final class Log: @unchecked Sendable {
        private let lock = ProbeLock()
        private var entries: [[String: Any]] = []
        private var finished = false
        func add(_ entry: [String: Any], done: Bool) {
            lock.lock()
            defer { lock.unlock() }
            entries.append(entry)
            if done { finished = true }
        }
        var calls: [[String: Any]] {
            lock.lock()
            defer { lock.unlock() }
            return entries
        }
        var done: Bool {
            lock.lock()
            defer { lock.unlock() }
            return finished
        }
    }
    func handler(_ log: Log, answer: Bool = true) -> (CFArray, Bool) -> Bool {
        return { errors, done in
            let elements = ((errors as NSArray) as? [Any]) ?? []
            let list = elements.map { element -> [String: Any] in
                if let error = element as? NSError { return describe(error) }
                return ["notError": true]
            }
            log.add(["errors": list, "done": done], done: done)
            return answer
        }
    }
    // Waits for the final call, then a little longer for any call after it.
    func settle(_ log: Log, _ timeout: TimeInterval = 0.3) {
        ProbeRunLoop.run(until: { log.done }, timeout: timeout)
        ProbeRunLoop.run(for: 0.05)
    }
    func report(_ log: Log, _ key: String) {
        r.record(key + ".count", log.calls.count)
        r.record(key + ".calls", log.calls)
    }
    let log = Log()
    CTFontManagerRegisterFontURLs([URL]() as CFArray, .process, true, handler(log))
    settle(log)
    report(log, "register")
    let other = Log()
    CTFontManagerUnregisterFontURLs([URL]() as CFArray, .process, handler(other))
    settle(other)
    report(other, "unregister")
    let kept = Log()
    CTFontManagerRegisterFontURLs([URL]() as CFArray, .persistent, true, handler(kept))
    settle(kept, 0.2)
    report(kept, "persistentRegister")
    let dropped = Log()
    CTFontManagerUnregisterFontURLs([URL]() as CFArray, .persistent, handler(dropped))
    settle(dropped, 0.2)
    report(dropped, "persistentUnregister")
    var scopes: [(String, CTFontManagerScope)] = [("none", .none)]
    if let three = CTFontManagerScope(rawValue: 3) { scopes.append(("three", three)) }
    for (key, scope) in scopes {
        let added = Log()
        CTFontManagerRegisterFontURLs([URL]() as CFArray, scope, true, handler(added))
        settle(added, 0.1)
        report(added, key + ".register")
        let removed = Log()
        CTFontManagerUnregisterFontURLs([URL]() as CFArray, scope, handler(removed))
        settle(removed, 0.1)
        report(removed, key + ".unregister")
    }
}
