// SPDX-License-Identifier: Apache-2.0
import CoreText
import CoreGraphics
import Foundation
import ProbeKit

func probe_CoreText_FontRegistration_list_family_both_faces(_ r: Recorder) {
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
    func postScriptNames() -> [String] {
        ((CTFontManagerCopyAvailablePostScriptNames() as NSArray) as? [String]) ?? []
    }
    func familyNames() -> [String] {
        ((CTFontManagerCopyAvailableFontFamilyNames() as NSArray) as? [String]) ?? []
    }
    func occurrences(_ list: [String], _ name: String) -> Int {
        list.filter { $0 == name }.count
    }
    let regular = fontURL("LiberationSans-Regular")
    let bold = fontURL("LiberationSans-Bold")
    cleanup([regular, bold])
    defer { cleanup([regular, bold]) }

    let psBefore = postScriptNames().count
    let familiesBefore = familyNames().count
    let log = Log()
    CTFontManagerRegisterFontURLs([bold, regular] as CFArray, .process, true, handler(log))
    settle(log)
    let ps = postScriptNames()
    let families = familyNames()
    r.record("regular", occurrences(ps, "LiberationSans"))
    r.record("bold", occurrences(ps, "LiberationSans-Bold"))
    r.record("family", occurrences(families, "Liberation Sans"))
    r.record("psAdded", ps.count - psBefore)
    r.record("familiesAdded", families.count - familiesBefore)
    if let first = ps.firstIndex(of: "LiberationSans"), let second = ps.firstIndex(of: "LiberationSans-Bold") {
        r.record("regularBeforeBold", first < second)
    }
    if let first = families.firstIndex(of: "BIZ UDGothic"), let second = families.firstIndex(of: "Liberation Sans") {
        r.record("bizBeforeLiberation", first < second)
    }
}
