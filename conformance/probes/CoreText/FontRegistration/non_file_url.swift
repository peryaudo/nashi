// SPDX-License-Identifier: Apache-2.0
import CoreText
import CoreGraphics
import Foundation
import ProbeKit

func probe_CoreText_FontRegistration_non_file_url(_ r: Recorder) {
    func describe(_ error: NSError) -> [String: Any] {
        var result: [String: Any] = [
            "domain": error.domain,
            "code": error.code,
            "keys": error.userInfo.keys.sorted()
        ]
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
    func registerOne(_ url: URL, _ scope: CTFontManagerScope) -> [String: Any] {
        var error: Unmanaged<CFError>?
        let success = CTFontManagerRegisterFontsForURL(url as CFURL, scope, &error)
        var result: [String: Any] = ["success": success, "hasError": error != nil]
        if let error {
            if let value = error.takeRetainedValue() as? NSError { result["error"] = describe(value) }
        }
        return result
    }
    func unregisterOne(_ url: URL, _ scope: CTFontManagerScope) -> [String: Any] {
        var error: Unmanaged<CFError>?
        let success = CTFontManagerUnregisterFontsForURL(url as CFURL, scope, &error)
        var result: [String: Any] = ["success": success, "hasError": error != nil]
        if let error {
            if let value = error.takeRetainedValue() as? NSError { result["error"] = describe(value) }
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
    guard let url = URL(string: "https://example.invalid/nashi-face.ttf") else { return }
    r.record("single", registerOne(url, .process))
    let log = Log()
    CTFontManagerRegisterFontURLs([url] as CFArray, .process, true, handler(log))
    settle(log)
    report(log, "array")
    r.record("unregisterSingle", unregisterOne(url, .process))
    let removed = Log()
    CTFontManagerUnregisterFontURLs([url] as CFArray, .process, handler(removed))
    settle(removed)
    report(removed, "unregisterArray")
}
