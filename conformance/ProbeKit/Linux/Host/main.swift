// SPDX-License-Identifier: Apache-2.0

// The Linux probe host (PROMPT.md §7.1): runs the staged probes a plan names, in the plan's
// order, on the main actor, and writes the result document of each. `../README.md` ("Plan",
// "Journal", "Output", "Exit statuses of the host") is the statement of everything this file
// shares with `../runner.py`, which builds it through tools/build and launches it.
//
// tools/build also builds this file for the Nashi target (`../target.py`), whose Foundation
// has the value types and the C library and not yet the classes: the host writes, locks, waits
// and reads the time with the C library, and what needs a run loop is ProbeKit's (`ProbeStart`).

#if NASHI_TARGET_PROBE_HOST
import CoreText
#endif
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

/// Writes all of `text` to a descriptor. False when the system refuses a part of it.
private func put(_ text: String, to descriptor: Int32) -> Bool {
    var rest = Array(text.utf8)[...]
    while !rest.isEmpty {
        let written = rest.withUnsafeBytes { write(descriptor, $0.baseAddress, $0.count) }
        if written < 0 && errno == EINTR {
            continue
        }
        if written <= 0 {
            return false
        }
        rest = rest.dropFirst(written)
    }
    return true
}

private func say(_ message: String) {
    _ = put("ProbeHost: " + message + "\n", to: STDERR_FILENO)
}

/// Nanoseconds of a clock that only goes forward.
private func monotonicNanoseconds() -> UInt64 {
    var now = timespec()
    guard clock_gettime(CLOCK_MONOTONIC, &now) == 0 else {
        fatalError("ProbeHost: the monotonic clock cannot be read")
    }
    return UInt64(now.tv_sec) * 1_000_000_000 + UInt64(now.tv_nsec)
}

/// The first 511 bytes of a file the kernel makes on reading, as text; nil where it cannot be read.
private func kernelText(_ path: String) -> String? {
    let descriptor = open(path, O_RDONLY | O_CLOEXEC)
    guard descriptor >= 0 else {
        return nil
    }
    defer { close(descriptor) }
    var bytes = [UInt8](repeating: 0, count: 511)
    let count = bytes.withUnsafeMutableBytes { read(descriptor, $0.baseAddress, $0.count) }
    return count > 0 ? String(decoding: bytes[..<count], as: UTF8.self) : nil
}

/// What the kernel says of the main thread, the one a probe runs on: the thread that leads the
/// process, whose figures are those of `/proc/self`.
private struct MainThread {
    /// Nanoseconds it has run, and nanoseconds it has stood runnable without a processor, up to
    /// the last time it was given one.
    var ran: UInt64
    var waited: UInt64

    /// Nil where the kernel keeps no such figures; it then has none or gives zeros.
    static func figures() -> MainThread? {
        let words = kernelText("/proc/self/schedstat")?.split(separator: " ")
        guard let words, words.count == 3, let ran = UInt64(words[0]), let waited = UInt64(words[1]), ran > 0 else {
            return nil
        }
        return MainThread(ran: ran, waited: waited)
    }

    /// Whether it is running or waiting for a processor: state `R` of `/proc/self/stat`, the word
    /// after the name in parentheses.
    static var runnable: Bool {
        let text = kernelText("/proc/self/stat")
        return text?.split(separator: ")").last?.split(separator: " ").first == "R"
    }
}

private func refuse(_ message: String) -> Never {
    say(message)
    exit(HostStatus.refused)
}

/// What one launch is asked to do, in the format of the section "Plan".
struct HostPlan {
    static let version = 2
    static let longestTimeoutMilliseconds = 900_000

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
    private let lock = ProbeLock()
    private let descriptor: Int32

    /// Creates the journal. Something already at `path` is never written through.
    init(path: String) throws {
        descriptor = open(path, O_WRONLY | O_CREAT | O_EXCL | O_CLOEXEC, 0o644)
        guard descriptor >= 0 else {
            throw HostError("the journal cannot be created in the output directory")
        }
    }

    deinit {
        close(descriptor)
    }

    func write(_ line: String) {
        lock.lock()
        defer { lock.unlock() }
        guard put(line + "\n", to: descriptor) else {
            fatalError("ProbeHost: the journal cannot be written (errno \(errno))")
        }
        say(line)
    }
}

/// Ends the process when a probe runs past its time (`../README.md`, "The time of a probe"). The
/// probe runs on the main thread and may never return, so the watch is kept on a thread of its own.
final class HostWatchdog: @unchecked Sendable {
    /// The wall-clock time after which a probe ends whatever it waited for, unless its limit is
    /// longer: the limit is then its bound.
    static let wallBoundSeconds: UInt64 = 600

    private struct Watch {
        var id: String
        var limit: UInt64
        var began: UInt64
        var waitedBefore: UInt64?
        /// The time the main thread had run at the last look after the limit's wall-clock time.
        var ranAtLastLook: UInt64?
    }

    private let lock = ProbeLock()
    private var current: Watch?
    private let journal: HostJournal

    init(journal: HostJournal) {
        self.journal = journal
        var thread = pthread_t()
        let status = pthread_create(&thread, nil, { watchdog in
            Unmanaged<HostWatchdog>.fromOpaque(watchdog!).takeUnretainedValue().watch()
        }, Unmanaged.passRetained(self).toOpaque())
        guard status == 0, pthread_detach(thread) == 0 else {
            fatalError("ProbeHost: the thread that watches the time cannot be started")
        }
    }

    func arm(id: String, milliseconds: Int) {
        let waited = MainThread.figures()?.waited
        lock.lock()
        current = Watch(id: id, limit: UInt64(milliseconds) * 1_000_000, began: monotonicNanoseconds(), waitedBefore: waited)
        lock.unlock()
    }

    /// Ends the watch and returns the probe's counted and waiting time in whole milliseconds,
    /// which add up to its wall-clock time.
    func disarm() -> (counted: UInt64, waiting: UInt64)? {
        let figures = MainThread.figures()
        lock.lock()
        defer {
            lock.unlock()
        }
        guard let watch = current else {
            return nil
        }
        current = nil
        let wall = monotonicNanoseconds() - watch.began
        let counted = (wall - HostWatchdog.waiting(figures, since: watch, wall: wall)) / 1_000_000
        return (counted, wall / 1_000_000 - counted)
    }

    /// What of `wall` the main thread stood runnable without a processor.
    private static func waiting(_ figures: MainThread?, since watch: Watch, wall: UInt64) -> UInt64 {
        guard let figures, let before = watch.waitedBefore, figures.waited > before else {
            return 0
        }
        return min(figures.waited - before, wall)
    }

    private func watch() -> Never {
        while true {
            usleep(10_000)
            lock.lock()
            if var watch = current {
                look(&watch)
                current = watch
            }
            lock.unlock()
        }
    }

    /// Ends the process if the probe is past its limit or the wall-clock bound.
    private func look(_ watch: inout Watch) {
        let wall = monotonicNanoseconds() - watch.began
        guard wall > watch.limit else {
            return
        }
        let figures = MainThread.figures()
        let waiting = HostWatchdog.waiting(figures, since: watch, wall: wall)
        // The kernel adds a wait to its figure when the wait ends: a thread that may be in one,
        // runnable and not seen to run since the look before, is judged at a later look.
        let ranBefore = watch.ranAtLastLook
        watch.ranAtLastLook = figures?.ran
        let counted = wall - waiting
        if wall <= max(HostWatchdog.wallBoundSeconds * 1_000_000_000, watch.limit) {
            guard counted > watch.limit else {
                return
            }
            if let figures, MainThread.runnable, ranBefore == nil || ranBefore == figures.ran {
                return
            }
        }
        // The two add up to the wall-clock time in whole milliseconds; each rounded down by itself could lose one.
        let milliseconds = counted / 1_000_000
        journal.write("timeout \(watch.id) \(milliseconds) \(wall / 1_000_000 - milliseconds)")
        _exit(HostStatus.timeout)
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
    /// Whether a probe of the plan is still to run.
    var more = true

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

    /// Puts the planned time zone into effect, as the `TZ` of the process, which Foundation reads
    /// when it is first asked for the current time zone, and journals the locale and time zone
    /// the probes will see by default. False when the time zone is not the planned one; the host
    /// then runs nothing. No public API sets the default locale, so it is reported and not required.
    func enterEnvironment() -> Bool {
        let zone = TimeZone(identifier: plan.timezone)
        if zone != nil {
            setenv("TZ", plan.timezone, 1)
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
        let time = watchdog.disarm()
        do {
            try Data(document.utf8).write(to: output.appendingPathComponent("\(index).json"), options: .atomic)
        } catch {
            fatalError("ProbeHost: a result document cannot be written: \(error)")
        }
        if let time {
            journal.write("time \(entry.id) \(time.counted) \(time.waiting)")
        }
        journal.write("done \(entry.id)")
        return true
    }
}

#if NASHI_TARGET_PROBE_HOST
/// Registers the font files `../runner.py` names, which the oracle app has from its launch, so
/// that no probe depends on an earlier one of its process having registered them.
private func registerFonts() throws {
    for path in (ProcessInfo.processInfo.environment["NASHI_PROBE_HOST_FONTS"] ?? "").split(separator: ":") {
        guard CTFontManagerRegisterFontsForURL(URL(fileURLWithPath: String(path)) as CFURL, .process, nil) else {
            throw HostError("the font \(path) cannot be registered")
        }
    }
}
#endif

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
        #if NASHI_TARGET_PROBE_HOST
        let executable = try FileManager.default.destinationOfSymbolicLink(atPath: "/proc/self/exe")
        let metadata = URL(fileURLWithPath: executable).deletingLastPathComponent()
            .appendingPathComponent("Info.plist")
        let info = try PropertyListSerialization.data(
            fromPropertyList: ["CFBundleIdentifier": "org.nashi.ProbeHost"], format: .xml, options: 0)
        try info.write(to: metadata, options: .atomic)
        try registerFonts()
        #endif
        run = try HostRun(plan: plan, table: ProbeHostStage.table, output: URL(fileURLWithPath: arguments[2], isDirectory: true))
    } catch {
        refuse("\(error)")
    }
    guard run.enterEnvironment() else {
        exit(HostStatus.environment)
    }
    // Each probe starts from the main run loop where this build of ProbeKit has one to turn
    // (`ProbeStart`), and is called directly otherwise.
    while run.more {
        guard ProbeStart.run(passLimit: HostStatus.passLimit, { run.more = run.runNext() }) else {
            say("the main run loop does not run what the host puts on it")
            exit(HostStatus.runLoopStuck)
        }
    }
    exit(HostStatus.ended)
}

hostMain()
