// SPDX-License-Identifier: Apache-2.0
import CoreText
import CoreGraphics
import Foundation
import ProbeKit

func probe_CoreText_FontRegistration_scope_raw_three(_ r: Recorder) {
    // The oracle's app holds the test fonts in its bundle; the target finds them beneath the checkout.
    func fontURL(_ filename: String) -> URL {
        let manager = FileManager.default
        if let bundled = Bundle.main.url(forResource: filename, withExtension: "ttf"),
           manager.fileExists(atPath: bundled.path) {
            return bundled
        }
        var directory = URL(fileURLWithPath: manager.currentDirectoryPath, isDirectory: true)
        for _ in 0..<32 {
            let candidate = directory.appendingPathComponent("conformance/fonts/" + filename + ".ttf")
            if manager.fileExists(atPath: candidate.path) { return candidate }
            let parent = directory.deletingLastPathComponent()
            if parent.path == directory.path { break }
            directory = parent
        }
        r.record("testFontFileMissing." + filename, true)
        return URL(fileURLWithPath: "conformance/fonts/" + filename + ".ttf")
    }
    func cleanup(_ urls: [URL]) {
        let scopes: [CTFontManagerScope] = [.none, .process, .persistent]
        for url in urls {
            for scope in scopes {
                var remaining = 3
                while remaining > 0 && CTFontManagerUnregisterFontsForURL(url as CFURL, scope, nil) { remaining -= 1 }
            }
        }
    }
    func found(_ name: String) -> Bool {
        CTFontCopyPostScriptName(CTFontCreateWithName(name as CFString, 16, nil)) as String == name
    }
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
    let regular = fontURL("LiberationSans-Regular")
    let bold = fontURL("LiberationSans-Bold")
    cleanup([regular, bold])
    defer { cleanup([regular, bold]) }

    for raw: UInt32 in [3, 4, 5, UInt32.max] {
        let prefix = raw == 3 ? "" : String(raw) + "."
        guard let scope = CTFontManagerScope(rawValue: raw) else {
            r.record(prefix + "scopeValue", false)
            continue
        }
        r.record(prefix + "single", registerOne(regular, scope))
        r.record(prefix + "found", found("LiberationSans"))
        r.record(prefix + "undone", unregisterOne(regular, scope))
        let log = Log()
        CTFontManagerRegisterFontURLs([regular] as CFArray, scope, true, handler(log))
        settle(log, 0.1)
        report(log, prefix + "array")
        r.record(prefix + "arrayFound", found("LiberationSans"))
        let undo = Log()
        CTFontManagerUnregisterFontURLs([regular] as CFArray, scope, handler(undo))
        settle(undo, 0.1)
        report(undo, prefix + "arrayUndone")
        _ = CTFontManagerUnregisterFontsForURL(regular as CFURL, scope, nil)
        cleanup([regular])
    }
}
