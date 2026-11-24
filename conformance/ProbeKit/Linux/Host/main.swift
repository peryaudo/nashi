// SPDX-License-Identifier: Apache-2.0

// The Linux probe host (PROMPT.md §7.1): runs the staged probes a plan names, in the plan's
// order, on the main actor, and writes the result document of each. `../README.md` ("Plan",
// "Journal", "Output", "Exit statuses of the host") is the statement of everything this file
// shares with `../runner.py`, which builds it through the build daemon and launches it.

import Foundation
import ProbeKit
import ProbeStage

/// The exit statuses of the host, as `../README.md` lists them.
enum HostStatus {
    static let ended: Int32 = 0
    static let refused: Int32 = 64
    static let environment: Int32 = 65
    static let timeout: Int32 = 70
    static let runLoopStuck: Int32 = 71
    /// The passes of the run loop within which a block put on it must have run.
    static let passLimit = 1_000_000
}

/// An input the host cannot use. The host never runs a probe after one.
struct HostError: Error, CustomStringConvertible {
    var description: String

    init(_ description: String) {
        self.description = description
    }
}

private func say(_ message: String) {
    FileHandle.standardError.write(Data(("ProbeHost: " + message + "\n").utf8))
}

private func refuse(_ message: String) -> Never {
    say(message)
    exit(HostStatus.refused)
}

/// What one launch is asked to do, in the format of the section "Plan".
struct HostPlan {
    static let version = 1
    static let longestTimeoutMilliseconds = 600_000

    struct Entry {
        var id: String
        var sourceSHA256: String
    }

    var stage = ""
    var timeoutMilliseconds = 0
    var timezone = ""
    var classes: Set<String> = []
    var probes: [Entry] = []

    private static let letters = "ABCDEFGHIJKLMNOPQRSTUVWXYZabcdefghijklmnopqrstuvwxyz"
    private static let digits = "0123456789"

    private static func made(_ text: Substring, of allowed: String) -> Bool {
        !text.isEmpty && text.utf8.count <= 255 && text.allSatisfy { allowed.contains($0) }
    }

    private static func isDigest(_ text: Substring) -> Bool {
        text.utf8.count == 64 && made(text, of: "0123456789abcdef")
    }

    private static func isProbeID(_ text: Substring) -> Bool {
        let components = text.split(separator: "/", omittingEmptySubsequences: false)
        return components.count == 3 && components.allSatisfy { made($0, of: letters + digits + "_") }
    }

    init(text: String) throws {
        var lines = text.split(separator: "\n", omittingEmptySubsequences: false)
        guard lines.count >= 2, lines.removeLast().isEmpty else {
            throw HostError("the plan does not end with a newline")
        }
        guard lines.removeFirst() == "plan \(HostPlan.version)" else {
            throw HostError("the plan is not of format \(HostPlan.version)")
        }
        var stated: Set<Substring> = []
        var seen: Set<String> = []
        for line in lines {
            let words = line.split(separator: " ", omittingEmptySubsequences: false)
            let word = words[0]
            let single = ["stage", "timeout_ms", "timezone"].contains(word)
            guard words.count == (word == "probe" ? 3 : 2) else {
                throw HostError("the plan has a line that does not fit: \(word)")
            }
            if single, !stated.insert(word).inserted {
                throw HostError("the plan states \(word) twice")
            }
            let value = words[1]
            switch word {
            case "stage":
                guard HostPlan.isDigest(value) else {
                    throw HostError("the plan's stage is not 64 lowercase hexadecimal digits")
                }
                stage = String(value)
            case "timeout_ms":
                guard HostPlan.made(value, of: HostPlan.digits), value.utf8.count <= 6, let number = Int(value),
                      number >= 1, number <= HostPlan.longestTimeoutMilliseconds else {
                    throw HostError("the plan's timeout_ms is not a whole number in 1...\(HostPlan.longestTimeoutMilliseconds)")
                }
                timeoutMilliseconds = number
            case "timezone":
                guard HostPlan.made(value, of: HostPlan.letters + HostPlan.digits + "_-+/") else {
                    throw HostError("the plan's timezone is not a time zone identifier")
                }
                timezone = String(value)
            case "class":
                guard HostPlan.made(value, of: HostPlan.letters + HostPlan.digits + "_"), !HostPlan.digits.contains(value.first!) else {
                    throw HostError("the plan names a class that is not a name")
                }
                guard classes.insert(String(value)).inserted else {
                    throw HostError("the plan names the class \(value) twice")
                }
            case "probe":
                guard HostPlan.isProbeID(value) else {
                    throw HostError("the plan names a probe that is not <Module>/<Area>/<name>")
                }
                guard HostPlan.isDigest(words[2]) else {
                    throw HostError("the plan gives a probe a source hash that is not 64 lowercase hexadecimal digits")
                }
                guard seen.insert(String(value)).inserted else {
                    throw HostError("the plan lists a probe twice")
                }
                probes.append(Entry(id: String(value), sourceSHA256: String(words[2])))
            default:
                throw HostError("the plan has a line that does not fit: \(word)")
            }
        }
        guard stated.count == 3 else {
            throw HostError("the plan lacks its stage, timeout_ms, or timezone")
        }
        guard !probes.isEmpty else {
            throw HostError("the plan lists no probes")
        }
    }
}

/// The record of a launch, one line per event, in the format of the section "Journal". A line
/// is handed to the system before the next thing happens, so the journal of a host that died
/// still says which probe it was running. Each line is also printed on standard error.
final class HostJournal: @unchecked Sendable {
    private let lock = NSLock()
    private let handle: FileHandle

    /// Creates the journal. Something already at `path` is never written through.
    init(path: String) throws {
        let descriptor = open(path, O_WRONLY | O_CREAT | O_EXCL | O_CLOEXEC, 0o644)
        guard descriptor >= 0 else {
            throw HostError("the journal cannot be created in the output directory")
        }
        handle = FileHandle(fileDescriptor: descriptor, closeOnDealloc: true)
    }

    func write(_ line: String) {
        lock.lock()
        defer { lock.unlock() }
        do {
            try handle.write(contentsOf: Data((line + "\n").utf8))
        } catch {
            fatalError("ProbeHost: the journal cannot be written: \(error)")
        }
        say(line)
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

    func arm(id: String, milliseconds: Int) {
        lock.lock()
        current = (id, DispatchTime.now().uptimeNanoseconds + UInt64(milliseconds) * 1_000_000)
        lock.unlock()
    }

    func disarm() {
        lock.lock()
        current = nil
        lock.unlock()
    }

    private func watch() {
        while true {
            Thread.sleep(forTimeInterval: 0.01)
            lock.lock()
            if let current, DispatchTime.now().uptimeNanoseconds > current.deadline {
                journal.write("timeout \(current.id)")
                _exit(HostStatus.timeout)
            }
            lock.unlock()
        }
    }
}

/// One launch of the host.
@MainActor
final class HostRun {
    private let plan: HostPlan
    private let table: [String: RegisteredProbe]
    private let output: URL
    private let journal: HostJournal
    private let watchdog: HostWatchdog
    private var next = 0

    init(plan: HostPlan, table rows: [RegisteredProbe], output: URL) throws {
        self.plan = plan
        var table: [String: RegisteredProbe] = [:]
        for row in rows {
            if table.updateValue(row, forKey: row.id) != nil {
                throw HostError("the registration table lists a probe twice")
            }
        }
        self.table = table
        self.output = output
        journal = try HostJournal(path: output.appendingPathComponent("journal.txt").path)
        watchdog = HostWatchdog(journal: journal)
        journal.write("begin \(plan.stage)")
    }

    /// Puts the planned time zone into effect and journals the locale and time zone the probes
    /// will see by default. False when the time zone is not the planned one; the host then
    /// runs nothing. No public API sets the default locale, so it is reported and not required.
    func enterEnvironment() -> Bool {
        let zone = TimeZone(identifier: plan.timezone)
        if let zone {
            NSTimeZone.default = zone
        }
        let actualLocale = Locale.current.identifier
        let actualZone = TimeZone.current.identifier
        journal.write("env \(actualLocale) \(actualZone)")
        if zone == nil || actualZone != zone?.identifier {
            journal.write("stop environment")
            return false
        }
        return true
    }

    /// Runs the next planned probe. Returns false when nothing is left to run.
    func runNext() -> Bool {
        guard next < plan.probes.count else {
            journal.write("end")
            return false
        }
        let index = next
        let entry = plan.probes[index]
        next += 1
        guard let probe = table[entry.id] else {
            journal.write("missing \(entry.id)")
            return true
        }
        journal.write("start \(entry.id)")
        watchdog.arm(id: entry.id, milliseconds: plan.timeoutMilliseconds)
        let recorder = Recorder(probeID: entry.id, publicClassNames: plan.classes)
        probe.run(recorder)
        let document = recorder.resultJSON(sourceSHA256: entry.sourceSHA256)
        watchdog.disarm()
        do {
            try Data(document.utf8).write(to: output.appendingPathComponent("\(index).json"), options: .atomic)
        } catch {
            fatalError("ProbeHost: a result document cannot be written: \(error)")
        }
        journal.write("done \(entry.id)")
        return true
    }
}

@MainActor
private func hostMain() -> Never {
    // Standard output is a file here, which the C library buffers: what a probe printed would be
    // lost when the probe ends the host, or would come out later, after the start of another.
    // Swift 6 does not let code name the mutable global `stdout`, so it is looked up.
    guard let symbol = dlsym(nil, "stdout"), let stream = symbol.assumingMemoryBound(to: UnsafeMutablePointer<FILE>?.self).pointee,
          setvbuf(stream, nil, _IONBF, 0) == 0 else {
        refuse("standard output cannot be made unbuffered")
    }
    let arguments = CommandLine.arguments
    guard arguments.count == 3 else {
        refuse("usage: ProbeHost <plan file> <output directory>")
    }
    guard let data = FileManager.default.contents(atPath: arguments[1]), let text = String(data: data, encoding: .utf8) else {
        refuse("the plan cannot be read as UTF-8 text")
    }
    let run: HostRun
    do {
        let plan = try HostPlan(text: text)
        guard let token = ProbeHostStage.token else {
            throw HostError("this host was built without a stage, so it holds no probes")
        }
        guard token == plan.stage else {
            throw HostError("this host was built from the stage \(token), and the plan is of the stage \(plan.stage)")
        }
        run = try HostRun(plan: plan, table: ProbeHostStage.table, output: URL(fileURLWithPath: arguments[2], isDirectory: true))
    } catch {
        refuse("\(error)")
    }
    guard run.enterEnvironment() else {
        exit(HostStatus.environment)
    }
    // Each probe starts from the run loop, not from a block of the main queue, so that a probe
    // that drives the run loop also gets what it put on the main queue, as in the oracle's host.
    // The host turns the run loop itself, without waiting, until the block has run.
    var more = true
    while more {
        var returned = false
        RunLoop.main.perform {
            MainActor.assumeIsolated {
                more = run.runNext()
                returned = true
            }
        }
        var passes = 0
        while !returned {
            _ = RunLoop.main.run(mode: .default, before: Date.distantPast)
            passes += 1
            if passes > HostStatus.passLimit {
                say("the main run loop does not run what the host puts on it")
                exit(HostStatus.runLoopStuck)
            }
        }
    }
    exit(HostStatus.ended)
}

hostMain()
