// SPDX-License-Identifier: Apache-2.0

import Foundation
import ProbeKit

/// An input the host cannot use. The host never runs a probe after one.
struct HostError: Error, Equatable, CustomStringConvertible {
    var message: String

    init(_ message: String) {
        self.message = message
    }

    var description: String { message }
}

/// A value of the plan's JSON. `JSONDecoder` decides each value's kind from the JSON text:
/// `true` is a boolean and never the number 1, and a number is never a string.
/// `JSONSerialization` is not used for this, because the type its values have, and what they
/// cast to, differs between Darwin's Foundation and swift-corelibs-foundation.
private enum PlanValue: Decodable {
    case null
    case bool(Bool)
    case number(Double)
    case string(String)
    case array([PlanValue])
    case object([String: PlanValue])

    init(from decoder: Decoder) throws {
        let container = try decoder.singleValueContainer()
        if container.decodeNil() {
            self = .null
        } else if let value = try? container.decode(Bool.self) {
            self = .bool(value)
        } else if let value = try? container.decode(String.self) {
            self = .string(value)
        } else if let value = try? container.decode(Double.self) {
            self = .number(value)
        } else if let value = try? container.decode([PlanValue].self) {
            self = .array(value)
        } else {
            self = .object(try container.decode([String: PlanValue].self))
        }
    }

    var number: Double? {
        if case .number(let value) = self { return value }
        return nil
    }

    var string: String? {
        if case .string(let value) = self { return value }
        return nil
    }
}

/// What one launch of the host is asked to do. The format is the section "Plan" of
/// `oracle/OracleHost/README.md`, which `oracle/OracleHost/run.py` writes.
struct HostPlan: Equatable {
    /// The `plan` number of that section.
    static let version = 1
    /// The longest time one probe may be given, in seconds.
    static let longestTimeout = 600.0

    struct Entry: Equatable {
        var id: String
        var sourceSHA256: String
    }

    var run: String
    var timeout: Double
    var locale: String
    var timezone: String
    var probes: [Entry]

    init(data: Data) throws {
        guard case .object(let plan)? = try? JSONDecoder().decode(PlanValue.self, from: data) else {
            throw HostError("the plan is not a JSON object")
        }
        guard let version = plan["plan"]?.number, version == Double(HostPlan.version) else {
            throw HostError("the plan is not of format \(HostPlan.version)")
        }
        let tokenCharacters = "ABCDEFGHIJKLMNOPQRSTUVWXYZabcdefghijklmnopqrstuvwxyz0123456789_-"
        guard let run = plan["run"]?.string, !run.isEmpty, run.allSatisfy({ tokenCharacters.contains($0) }) else {
            throw HostError("the plan's run token is missing or holds something other than letters, digits, '_', and '-'")
        }
        guard let timeout = plan["timeout_seconds"]?.number, timeout.isFinite, timeout > 0, timeout <= HostPlan.longestTimeout else {
            throw HostError("the plan's timeout_seconds is not a number above 0 and at most \(Int(HostPlan.longestTimeout))")
        }
        guard let locale = plan["locale"]?.string, !locale.isEmpty, let timezone = plan["timezone"]?.string, !timezone.isEmpty else {
            throw HostError("the plan names no locale or no time zone")
        }
        guard case .array(let rows)? = plan["probes"], !rows.isEmpty else {
            throw HostError("the plan lists no probes")
        }
        var probes: [Entry] = []
        var seen: Set<String> = []
        let hexadecimal = "0123456789abcdef"
        for row in rows {
            guard case .object(let row) = row, let id = row["id"]?.string, let digest = row["source_sha256"]?.string else {
                throw HostError("a probe of the plan lacks its id or its source_sha256")
            }
            guard HostPlan.isProbeID(id) else {
                throw HostError("the plan's probe \"\(id)\" is not <Module>/<Area>/<name>")
            }
            guard digest.utf8.count == 64, digest.allSatisfy({ hexadecimal.contains($0) }) else {
                throw HostError("the source_sha256 of \(id) is not 64 lowercase hexadecimal digits")
            }
            guard seen.insert(id).inserted else {
                throw HostError("the plan lists \(id) twice")
            }
            probes.append(Entry(id: id, sourceSHA256: digest))
        }
        self.run = run
        self.timeout = timeout
        self.locale = locale
        self.timezone = timezone
        self.probes = probes
    }

    /// Whether `id` is `<Module>/<Area>/<name>` as `tools/gen-registry` takes it from a path: each
    /// part ASCII letters, digits, and `_`, the module and the area starting with a letter.
    static func isProbeID(_ id: String) -> Bool {
        let letters = "ABCDEFGHIJKLMNOPQRSTUVWXYZabcdefghijklmnopqrstuvwxyz"
        let allowed = letters + "0123456789_"
        let components = id.split(separator: "/", omittingEmptySubsequences: false)
        return components.count == 3 && components.allSatisfy { component in
            !component.isEmpty && component.allSatisfy { allowed.contains($0) }
        } && components.prefix(2).allSatisfy { letters.contains($0.first!) }
    }
}

/// The record of a launch, one line per event, in the format of the section "Journal" of
/// `oracle/OracleHost/README.md`. Every line is on disk before the next thing happens, so the
/// journal of a host that died still says which probe it was running.
final class HostJournal: @unchecked Sendable {
    private let lock = NSLock()
    private let handle: FileHandle

    init(url: URL) throws {
        guard FileManager.default.createFile(atPath: url.path, contents: nil) else {
            throw HostError("the journal \(url.path) cannot be created")
        }
        handle = try FileHandle(forWritingTo: url)
    }

    func write(_ line: String) {
        lock.lock()
        defer { lock.unlock() }
        do {
            try handle.write(contentsOf: Data((line + "\n").utf8))
            try handle.synchronize()
        } catch {
            fatalError("OracleHost: the journal cannot be written: \(error)")
        }
        FileHandle.standardError.write(Data(("OracleHost: " + line + "\n").utf8))
    }
}

/// Ends the process when a probe runs past its time. The probe runs on the main thread and may
/// never return, so the watch is kept on a thread of its own.
final class HostWatchdog: @unchecked Sendable {
    private let lock = NSLock()
    private var current: (id: String, deadline: UInt64)?
    private let journal: HostJournal

    init(journal: HostJournal) {
        self.journal = journal
        let thread = Thread { [self] in watch() }
        thread.start()
    }

    func arm(id: String, timeout: Double) {
        lock.lock()
        current = (id, DispatchTime.now().uptimeNanoseconds + UInt64(timeout * 1_000_000_000))
        lock.unlock()
    }

    func disarm() {
        lock.lock()
        current = nil
        lock.unlock()
    }

    private func watch() {
        while true {
            Thread.sleep(forTimeInterval: 0.02)
            lock.lock()
            if let current, DispatchTime.now().uptimeNanoseconds > current.deadline {
                journal.write("timeout \(current.id)")
                _exit(HostRun.timeoutExitStatus)
            }
            lock.unlock()
        }
    }
}

/// One launch of the host: reads `plan.json` in `directory`, runs the planned probes in order
/// on the main actor, and writes the journal, the result documents, and the screenshots below
/// `directory/out` (sections "Plan", "Journal", and "Output" of `oracle/OracleHost/README.md`).
final class HostRun: @unchecked Sendable {
    /// The exit status of a host that ended itself because a probe ran past its time.
    static let timeoutExitStatus: Int32 = 70

    let plan: HostPlan
    private let table: [String: RegisteredProbe]
    private let publicClassNames: Set<String>
    private let output: URL
    private let journal: HostJournal
    private let watchdog: HostWatchdog
    private var next = 0
    private var finished = false

    init(directory: URL, table rows: [RegisteredProbe], publicClassNames: Set<String>) throws {
        let planURL = directory.appendingPathComponent("plan.json")
        guard let data = try? Data(contentsOf: planURL) else {
            throw HostError("the plan \(planURL.path) cannot be read")
        }
        plan = try HostPlan(data: data)
        var table: [String: RegisteredProbe] = [:]
        for row in rows {
            if table.updateValue(row, forKey: row.id) != nil {
                throw HostError("the registration table lists \(row.id) twice")
            }
        }
        self.table = table
        self.publicClassNames = publicClassNames
        output = directory.appendingPathComponent("out")
        let files = FileManager.default
        if (try? output.checkResourceIsReachable()) == true || files.fileExists(atPath: output.path) {
            try files.removeItem(at: output)
        }
        try files.createDirectory(at: output, withIntermediateDirectories: true)
        journal = try HostJournal(url: output.appendingPathComponent("journal.txt"))
        watchdog = HostWatchdog(journal: journal)
        journal.write("begin \(plan.run)")
        finished = !enterEnvironment()
    }

    /// Puts the planned time zone into effect and reports the locale and time zone the probes
    /// will see. A host that is not in the planned environment runs nothing.
    private func enterEnvironment() -> Bool {
        let zone = TimeZone(identifier: plan.timezone)
        if let zone {
            NSTimeZone.default = zone
        }
        let expectedLocale = Locale(identifier: plan.locale).identifier
        let actualLocale = Locale.current.identifier
        let actualZone = TimeZone.current.identifier
        let report: [String: Any] = [
            "locale": actualLocale,
            "locale_expected": expectedLocale,
            "timezone": actualZone,
            "timezone_expected": zone.map { $0.identifier as Any } ?? NSNull(),
        ]
        guard let line = try? JSONSerialization.data(withJSONObject: report, options: [.sortedKeys]) else {
            fatalError("OracleHost: the environment cannot be reported")
        }
        journal.write("env " + String(decoding: line, as: UTF8.self))
        if actualLocale != expectedLocale || zone == nil || actualZone != zone?.identifier {
            journal.write("stop environment")
            return false
        }
        return true
    }

    /// Runs the next planned probe. Returns false when nothing is left to run.
    @MainActor
    func runNext() -> Bool {
        if finished {
            return false
        }
        guard next < plan.probes.count else {
            journal.write("end")
            finished = true
            return false
        }
        let entry = plan.probes[next]
        next += 1
        guard let probe = table[entry.id] else {
            journal.write("missing \(entry.id)")
            return true
        }
        journal.write("start \(entry.id)")
        watchdog.arm(id: entry.id, timeout: plan.timeout)
        let recorder = Recorder(probeID: entry.id, publicClassNames: publicClassNames)
        probe.run(recorder)
        let document = recorder.resultJSON(sourceSHA256: entry.sourceSHA256)
        let screenshots = recorder.screenshots
        watchdog.disarm()
        do {
            let result = output.appendingPathComponent("results/\(entry.id).json")
            try FileManager.default.createDirectory(at: result.deletingLastPathComponent(), withIntermediateDirectories: true)
            try Data(document.utf8).write(to: result, options: .atomic)
            if !screenshots.isEmpty {
                let directory = output.appendingPathComponent("shots/\(entry.id)")
                try FileManager.default.createDirectory(at: directory, withIntermediateDirectories: true)
                for screenshot in screenshots {
                    try screenshot.png.write(to: directory.appendingPathComponent(screenshot.key + ".png"), options: .atomic)
                }
            }
        } catch {
            fatalError("OracleHost: the result of \(entry.id) cannot be written: \(error)")
        }
        journal.write("done \(entry.id)")
        return true
    }
}
