// SPDX-License-Identifier: Apache-2.0

import Glibc
internal import Synchronization

public enum NashiCostPart: String, CaseIterable, Sendable {
    case startup, bodies, canvas, timeline
    case passInitial, passState, passTimeline, passOpacity, passColor, passOffset, passScale, passOther, passLayout
    case animationSteps, layout, textMeasure, textLayout
    case graphicsFill, graphicsStroke, graphicsText, graphicsImage, graphicsLayer
    case trialFill, trialStroke, trialText, trialImage, trialLayer
    case imageDecode, imageScale, paintShapes, paintTexts, paintImages, paintShadows, paintGroups, statusBar, png, rest
}

public enum NashiCostParts {
    public static let enabled = getenv("NASHI_COST_PARTS") != nil

    private struct Sample {
        var nanoseconds: Int64 = 0
        var calls = 0
    }

    private struct ThreadParts {
        let clock: clockid_t
        var last: Int64
        var stack: [NashiCostPart]
    }

    private struct Totals {
        var samples: [NashiCostPart: Sample] = [:]
        var previous: [NashiCostPart: Sample] = [:]
        var threads: [pthread_t: ThreadParts] = [:]

        mutating func accrue(_ thread: inout ThreadParts) {
            let now = processorTime(thread.clock)
            samples[thread.stack.last!, default: Sample()].nanoseconds += now - thread.last
            thread.last = now
        }

        mutating func accrueActiveThreads() {
            for id in Array(threads.keys) {
                var thread = threads[id]!
                accrue(&thread)
                threads[id] = thread
            }
        }

        var attributed: Int64 {
            samples.reduce(0) { sum, entry in
                entry.key == .rest ? sum : sum + entry.value.nanoseconds
            }
        }
    }

    private static let totals = Mutex(Totals())

    private static func processorTime(_ clock: clockid_t) -> Int64 {
        var time = timespec()
        precondition(clock_gettime(clock, &time) == 0)
        return Int64(time.tv_sec) * 1_000_000_000 + Int64(time.tv_nsec)
    }

    public static func enteredMain() {
        guard enabled else { return }
        totals.withLock {
            if $0.samples[.startup] == nil {
                $0.accrueActiveThreads()
                let process = processorTime(CLOCK_PROCESS_CPUTIME_ID)
                $0.samples[.startup] = Sample(nanoseconds: process - $0.attributed, calls: 1)
            }
        }
    }

    public static func begin(_ part: NashiCostPart, counting: Bool = true) -> pthread_t? {
        guard enabled else { return nil }
        let id = pthread_self()
        totals.withLock { totals in
            if var thread = totals.threads[id] {
                totals.accrue(&thread)
                thread.stack.append(part)
                totals.threads[id] = thread
            } else {
                var clock: clockid_t = 0
                precondition(pthread_getcpuclockid(id, &clock) == 0)
                totals.threads[id] = ThreadParts(clock: clock, last: processorTime(clock), stack: [part])
            }
            if counting { totals.samples[part, default: Sample()].calls += 1 }
        }
        return id
    }

    public static func end(_ id: pthread_t?) {
        guard let id else { return }
        totals.withLock { totals in
            var thread = totals.threads.removeValue(forKey: id)!
            totals.accrue(&thread)
            thread.stack.removeLast()
            if !thread.stack.isEmpty { totals.threads[id] = thread }
        }
    }

    public static func measure<T>(_ part: NashiCostPart, counting: Bool = true, _ work: () throws -> T) rethrows -> T {
        let stamp = begin(part, counting: counting)
        defer { end(stamp) }
        return try work()
    }

    public static func report() {
        guard enabled else { return }
        totals.withLock { totals in
            totals.accrueActiveThreads()
            let process = processorTime(CLOCK_PROCESS_CPUTIME_ID)
            totals.samples[.rest] = Sample(nanoseconds: process - totals.attributed)
            func milliseconds(_ ns: Int64) -> String {
                let fraction = String(abs(ns % 1_000_000))
                let sign = ns < 0 ? "-" : ""
                return "\(sign)\(abs(ns / 1_000_000))." + String(repeating: "0", count: 6 - fraction.count) + fraction
            }
            var lines = ""
            for part in NashiCostPart.allCases {
                let total = totals.samples[part, default: Sample()]
                let previous = totals.previous[part, default: Sample()]
                lines += "nashi-cost \(part.rawValue) \(milliseconds(total.nanoseconds)) \(total.calls) \(milliseconds(total.nanoseconds - previous.nanoseconds)) \(total.calls - previous.calls)\n"
            }
            totals.previous = totals.samples
            lines.withUTF8 { bytes in
                guard let base = bytes.baseAddress else { return }
                var offset = 0
                while offset < bytes.count {
                    let written = write(STDERR_FILENO, base.advanced(by: offset), bytes.count - offset)
                    if written < 0 && errno == EINTR { continue }
                    guard written > 0 else { break }
                    offset += written
                }
            }
        }
    }
}
