// SPDX-License-Identifier: Apache-2.0
// The program Loops exercises cases beyond the public RunLoop and Timer probes on the
// Nashi target (docs/spec/Foundation/RunLoop.md, "Not probed"): the loops of two threads,
// wakeups, the schedule of a repeating timer against the clock, times that are no number,
// descriptions, and the main Dispatch queue. Without an argument it prints one line for every
// check that fails and, last, the number of checks made, which the test states. With an argument
// it reaches the call the argument names and must not come back.

import Foundation

nonisolated(unsafe) var checks = 0

func check(_ holds: Bool, _ what: String, line: Int = #line) {
    checks += 1
    if !holds {
        print("main.swift:\(line): \(what)")
    }
}

if CommandLine.arguments.count > 1 {
    switch CommandLine.arguments[1] {
    case "cf-run-loop": _ = RunLoop.current.getCFRunLoop()
    case "empty-modes": RunLoop.current.perform(inModes: []) {}
    default: break
    }
    print("returned from", CommandLine.arguments[1])
    exit(0)
}

/// What two threads tell each other, behind a lock of its own.
final class Shared: @unchecked Sendable {
    private let mutex = UnsafeMutablePointer<pthread_mutex_t>.allocate(capacity: 1)
    private var flags: [String: Bool] = [:]
    private var numbers: [String: Double] = [:]
    private var objects: [String: AnyObject] = [:]

    init() {
        pthread_mutex_init(mutex, nil)
    }

    subscript(flag name: String) -> Bool {
        get { locked { flags[name] ?? false } }
        set { locked { flags[name] = newValue } }
    }

    subscript(number name: String) -> Double {
        get { locked { numbers[name] ?? 0 } }
        set { locked { numbers[name] = newValue } }
    }

    subscript(object name: String) -> AnyObject? {
        get { locked { objects[name] } }
        set { locked { objects[name] = newValue } }
    }

    func add(_ amount: Double, to name: String) {
        locked { numbers[name] = (numbers[name] ?? 0) + amount }
    }

    private func locked<T>(_ body: () -> T) -> T {
        pthread_mutex_lock(mutex)
        defer { pthread_mutex_unlock(mutex) }
        return body()
    }

    /// Waits, at most ten seconds, until the flag is set.
    func wait(for name: String) -> Bool {
        for _ in 0..<10_000 {
            if self[flag: name] {
                return true
            }
            usleep(1000)
        }
        return false
    }
}

final class Body {
    let run: () -> Void

    init(_ run: @escaping () -> Void) {
        self.run = run
    }
}

func thread(_ body: @escaping () -> Void) -> pthread_t {
    var made = pthread_t()
    let status = pthread_create(&made, nil, { context in
        Unmanaged<Body>.fromOpaque(context!).takeRetainedValue().run()
        return nil
    }, Unmanaged.passRetained(Body(body)).toOpaque())
    precondition(status == 0)
    return made
}

let loop = RunLoop.current
let past = Date(timeIntervalSinceReferenceDate: 1000)
let never = Date(timeIntervalSinceReferenceDate: 4_000_000_000)

// The loops of two threads.
do {
    check(loop === RunLoop.main && RunLoop.current === loop, "the first thread's loop is the main loop")
    let shared = Shared()
    let second = thread {
        let mine = RunLoop.current
        shared[flag: "another"] = mine !== RunLoop.main
        shared[flag: "one"] = mine === RunLoop.current
        shared[object: "main"] = RunLoop.main
        // Nothing is attached to the loop of a thread of the program's own.
        shared[flag: "default-ran"] = mine.run(mode: .default, before: Date.distantFuture)
        mine.run()
        mine.run(until: Date.distantFuture)
        shared[flag: "limit-is-nil"] = mine.limitDate(forMode: .default) == nil
        // A timer under the common name is in the default mode there too, and the run ends
        // when the mode holds nothing any more.
        let timer = Timer(fire: past, interval: 0, repeats: false) { _ in shared.add(1, to: "common") }
        mine.add(timer, forMode: .common)
        let started = Date()
        shared[flag: "common-ran"] = mine.run(mode: .default, before: Date(timeIntervalSinceNow: 5))
        shared[number: "common-took"] = Date().timeIntervalSince(started)
    }
    pthread_join(second, nil)
    check(shared[flag: "another"] && shared[flag: "one"], "a second thread has a loop of its own, the same at every call")
    check(shared[object: "main"] === loop, "RunLoop.main is the first thread's loop on every thread")
    check(!shared[flag: "default-ran"] && shared[flag: "limit-is-nil"], "the default mode of a second thread's loop holds nothing, and run() and run(until:) return")
    check(shared[flag: "common-ran"] && shared[number: "common"] == 1 && shared[number: "common-took"] < 2,
          "a timer under the common name fires in the default mode of a second thread")
}

final class Leaver: NSObject {
    let leave: @Sendable () -> Void

    init(_ leave: @escaping @Sendable () -> Void) {
        self.leave = leave
    }

    @objc func go(_ argument: Any?) {
        leave()
    }
}

// A loop that waits is woken from another thread: by a block queued on it, by a timer added to
// it, and by a message scheduled on it.
for waker in ["block", "timer", "message"] {
    let shared = Shared()
    let mode = RunLoop.Mode("test.Loops.wake." + waker)
    let second = thread {
        let mine = RunLoop.current
        let port = Port()
        mine.add(port, forMode: mode)
        shared[object: "loop"] = mine
        shared[object: "port"] = port
        shared[flag: "waiting"] = true
        let started = Date()
        shared[flag: "ran"] = mine.run(mode: mode, before: Date(timeIntervalSinceNow: 3))
        shared[number: "took"] = Date().timeIntervalSince(started)
    }
    check(shared.wait(for: "waiting"), "the second thread reached its run")
    usleep(50_000)
    let woken = shared[object: "loop"] as! RunLoop
    let asked = Date()
    let leave: @Sendable () -> Void = {
        shared[number: "left-after"] = Date().timeIntervalSince(asked)
        shared[flag: "on-its-thread"] = RunLoop.current === shared[object: "loop"]
        RunLoop.current.remove(shared[object: "port"] as! Port, forMode: mode)
    }
    if waker == "block" {
        woken.perform(inModes: [mode], block: leave)
    } else if waker == "message" {
        woken.perform(#selector(Leaver.go(_:)), target: Leaver(leave), argument: nil, order: 0, modes: [mode])
    } else {
        woken.add(Timer(fire: past, interval: 0, repeats: false) { _ in leave() }, forMode: mode)
    }
    pthread_join(second, nil)
    check(shared[flag: "on-its-thread"] && shared[number: "left-after"] < 1.5, "the \(waker) woke the loop and ran on its thread")
    if waker == "message" {
        // The loop looks at what the mode holds when an iteration ends, and nothing ends this one.
        check(shared[flag: "ran"] && shared[number: "took"] > 2.5, "after a message the run goes on to its limit")
    } else {
        check(shared[flag: "ran"] && shared[number: "took"] < 1.5, "and the run ended when the mode held nothing")
    }
}

// A repeating timer keeps to the schedule of its first date and its interval.
do {
    let shared = Shared()
    let mode = RunLoop.Mode("test.Loops.schedule")
    let first = Date(timeIntervalSinceNow: 0.02)
    let timer = Timer(fire: first, interval: 0.03, repeats: true) { _ in
        // The first call takes longer than two intervals.
        if shared[number: "calls"] == 0 {
            usleep(70_000)
        }
        shared.add(1, to: "calls")
    }
    loop.add(timer, forMode: mode)
    check(timer.fireDate == first, "the fire date of a new timer is the date given")
    let end = Date(timeIntervalSinceNow: 5)
    var points: [Double] = []
    var seen = 0.0
    while shared[number: "calls"] < 4 && Date() < end {
        loop.run(mode: mode, before: Date(timeIntervalSinceNow: 0.005))
        if shared[number: "calls"] > seen {
            seen = shared[number: "calls"]
            points.append(timer.fireDate.timeIntervalSince(first) / 0.03)
        }
    }
    check(shared[number: "calls"] == 4, "the timer fired four times")
    check(points.allSatisfy { abs($0 - $0.rounded()) < 0.01 }, "every next fire date is a whole number of intervals after the first: \(points)")
    check(points.first.map { $0 > 2.99 } ?? false, "the points that passed during a long call are not made up: \(points)")
    check(zip(points, points.dropFirst()).allSatisfy { $0 < $1 }, "the fire date moves on with every firing: \(points)")
    timer.invalidate()
}

// A message scheduled while a run goes on is sent at the start of its next iteration.
do {
    final class Taker: NSObject {
        var calls = 0
        var firingsBefore = -1
        var firings = 0
        @objc func take(_ argument: Any?) {
            calls += 1
            firingsBefore = firings
        }
    }
    let taker = Taker()
    let mode = RunLoop.Mode("test.Loops.message")
    let timer = Timer(timeInterval: 0.05, repeats: true) { _ in
        taker.firings += 1
        if taker.firings == 1 {
            RunLoop.current.perform(#selector(Taker.take(_:)), target: taker, argument: nil, order: 0, modes: [mode])
        }
    }
    loop.add(timer, forMode: mode)
    loop.run(mode: mode, before: Date(timeIntervalSinceNow: 0.4))
    check(taker.calls == 1, "a message scheduled from a timer's block is sent in the run that goes on: \(taker.calls)")
    check(taker.firingsBefore == 1, "and at the start of the iteration that follows the firing, before the timer fires again: \(taker.firingsBefore)")
    loop.perform(inModes: [mode]) { loop.perform(#selector(Taker.take(_:)), target: taker, argument: nil, order: 0, modes: [mode]) }
    loop.run(mode: mode, before: Date(timeIntervalSinceNow: 0.2))
    check(taker.calls == 2, "one scheduled from a queued block likewise: \(taker.calls)")
    timer.invalidate()
    loop.perform(#selector(Taker.take(_:)), target: taker, argument: nil, order: 0, modes: [mode])
    check(!loop.run(mode: mode, before: Date(timeIntervalSinceNow: 0.05)) && taker.calls == 2, "a message alone starts no run")
    loop.cancelPerformSelectors(withTarget: taker)
}

// In a mode where nothing else makes the loop go round, a message scheduled from a queued block
// brings its own iteration about, and one scheduled from a performed method waits for the next.
do {
    final class Chain: NSObject {
        var log: [String] = []
        let mode = RunLoop.Mode("test.Loops.still")

        @objc func first(_ argument: Any?) {
            log.append("first")
            RunLoop.current.perform(#selector(Chain.second(_:)), target: self, argument: nil, order: 0, modes: [mode])
        }

        @objc func second(_ argument: Any?) {
            log.append("second")
        }
    }
    let chain = Chain()
    let port = Port()
    loop.add(port, forMode: chain.mode)
    loop.perform(inModes: [chain.mode]) { loop.perform(#selector(Chain.first(_:)), target: chain, argument: nil, order: 0, modes: [chain.mode]) }
    let started = Date()
    loop.run(mode: chain.mode, before: Date(timeIntervalSinceNow: 0.2))
    check(chain.log == ["first"] && Date().timeIntervalSince(started) > 0.15,
          "a message from a queued block is sent in the same run, one from a performed method is not, and the run goes on to its limit: \(chain.log)")
    loop.run(mode: chain.mode, before: Date(timeIntervalSinceNow: 0.02))
    check(chain.log == ["first", "second"], "which the next run sends: \(chain.log)")
    loop.remove(port, forMode: chain.mode)
}

// The limit date asked for inside a timer's own block is that timer's date, which moves only
// when the block has returned; a date of zero seconds reads as no timer.
do {
    let shared = Shared()
    for (name, date) in [("past", past), ("zero", Date(timeIntervalSinceReferenceDate: 0))] {
        let mode = RunLoop.Mode("test.Loops.limit." + name)
        let timer = Timer(fire: date, interval: 1000, repeats: true) { _ in
            if shared[number: name + "-calls"] == 0 {
                shared[number: name] = RunLoop.current.limitDate(forMode: mode)?.timeIntervalSinceReferenceDate ?? -1
            }
            shared.add(1, to: name + "-calls")
        }
        let other = Timer(fire: never, interval: 0, repeats: false) { _ in }
        loop.add(timer, forMode: mode)
        loop.add(other, forMode: mode)
        let end = Date(timeIntervalSinceNow: 2)
        while shared[number: name + "-calls"] == 0 && Date() < end {
            loop.run(mode: mode, before: Date(timeIntervalSinceNow: 0.01))
        }
        timer.invalidate()
        other.invalidate()
    }
    check(shared[number: "past-calls"] == 1 && shared[number: "past"] == 1000, "the firing timer's own date: \(shared[number: "past"])")
    check(shared[number: "zero-calls"] == 1 && shared[number: "zero"] == Date.distantFuture.timeIntervalSinceReferenceDate,
          "the distant future for a first timer whose date is zero seconds: \(shared[number: "zero"])")
}

// Times that are no number or are infinite stop no run.
do {
    let shared = Shared()
    let mode = RunLoop.Mode("test.Loops.numbers")
    let odd = Timer(fire: Date(timeIntervalSinceReferenceDate: .nan), interval: .nan, repeats: true) { _ in shared.add(1, to: "calls") }
    check(odd.timeInterval.isNaN && odd.isValid, "an interval that is no number is kept")
    loop.add(odd, forMode: mode)
    var started = Date()
    check(loop.run(mode: mode, before: Date(timeIntervalSinceReferenceDate: .nan)) && Date().timeIntervalSince(started) < 1,
          "a limit that is no number has been reached")
    started = Date()
    check(loop.run(mode: mode, before: Date(timeIntervalSinceNow: 0.05)) && Date().timeIntervalSince(started) < 1 && shared[number: "calls"] == 0,
          "a timer whose date is no number does not fire and does not keep a run from its limit")
    odd.tolerance = .nan
    odd.fireDate = Date(timeIntervalSinceReferenceDate: -.infinity)
    let end = Date(timeIntervalSinceNow: 2)
    while shared[number: "calls"] == 0 && Date() < end {
        loop.run(mode: mode, before: Date(timeIntervalSinceNow: 0.01))
    }
    check(shared[number: "calls"] == 1, "a date infinitely long ago is due, and a timer with an interval that is no number fires once for it")
    started = Date()
    check(loop.run(mode: mode, before: Date(timeIntervalSinceNow: 0.05)) && Date().timeIntervalSince(started) < 1 && shared[number: "calls"] == 1,
          "after which it is not due again within a run")
    odd.invalidate()
    let endless = Timer(timeInterval: .infinity, repeats: true) { _ in }
    check(endless.timeInterval == .infinity && endless.fireDate == Date(timeIntervalSinceReferenceDate: 4_039_289_856),
          "an infinite interval is kept, and a fire date is no later than the latest a timer keeps")
    endless.tolerance = 7
    check(endless.tolerance == 7, "half an infinite interval caps no tolerance")
    endless.invalidate()
    let late = Timer(fire: Date(timeIntervalSinceReferenceDate: .infinity), interval: 0, repeats: false) { _ in }
    check(late.fireDate == Date(timeIntervalSinceReferenceDate: 4_039_289_856), "the same for a date given")
    late.tolerance = -3
    check(late.tolerance == 0, "a timer that does not repeat has no tolerance below zero")
    late.invalidate()
}

// A timer is in one loop only, and a loop made by the initializer is a loop of its own.
do {
    let mode = RunLoop.Mode("test.Loops.one-loop")
    let stranger = RunLoop()
    let timer = Timer(fire: never, interval: 0, repeats: false) { _ in }
    loop.add(timer, forMode: mode)
    stranger.add(timer, forMode: mode)
    check(!stranger.run(mode: mode, before: Date()) && loop.run(mode: mode, before: Date()), "a timer that is in one loop is added to no other")
    check(stranger.currentMode == nil && !stranger.run(mode: .default, before: Date()), "a loop that is no thread's holds nothing")
    timer.invalidate()
    check(!loop.run(mode: .common, before: Date()), "the common name is no mode to run in")
}

// What a timer drops when it is invalidated may use the loop while it goes away.
do {
    final class Leaving: NSObject {
        let shared: Shared

        init(_ shared: Shared) {
            self.shared = shared
        }

        deinit {
            let timer = Timer(timeInterval: 100, repeats: false) { _ in }
            RunLoop.current.add(timer, forMode: RunLoop.Mode("test.Loops.leaving"))
            timer.invalidate()
            shared[flag: "left"] = RunLoop.current.currentMode != RunLoop.Mode("test.Loops.leaving")
        }

        @objc func tick(_ timer: Timer) {}
    }
    let shared = Shared()
    var target: Leaving? = Leaving(shared)
    let timer = Timer(timeInterval: 100, target: target!, selector: #selector(Leaving.tick(_:)), userInfo: nil, repeats: false)
    loop.add(timer, forMode: RunLoop.Mode("test.Loops.leaving"))
    target = nil
    check(!shared[flag: "left"], "a valid timer keeps its target")
    timer.invalidate()
    check(shared[flag: "left"], "an invalidated timer lets go of its target, whose deinit may use timers and the loop")
}

// Descriptions.
do {
    let timer = Timer(fire: never, interval: 0, repeats: false) { _ in }
    let address = String(UInt(bitPattern: Unmanaged.passUnretained(timer).toOpaque()), radix: 16)
    check(timer.description == "<NSTimer: 0x\(address)>" && "\(timer)" == timer.description && timer.debugDescription == timer.description,
          "a timer is described as the root class describes an object: \(timer.description)")
    timer.invalidate()
    let one = loop.description
    let two = String(describing: loop)
    check(one.hasPrefix("<NSRunLoop: 0x") && one.contains("kCFRunLoopDefaultMode") && one != two && loop.debugDescription != loop.debugDescription,
          "a run loop's description names its modes and the reading of the clock, so no two are the same")
    check(String(format: "%@", timer) == timer.description && String(format: "%@", loop).hasPrefix("<NSRunLoop: 0x"), "%@ prints the description")
    check(String(describing: RunLoop.Mode("m")) == "NSRunLoopMode(_rawValue: m)" && String(reflecting: RunLoop.Mode.default) == "__C.NSRunLoopMode(_rawValue: kCFRunLoopDefaultMode)",
          "a mode is described as the structure Swift imports for the string type")
}

// Dispatch work uses the process main thread and preserves the order of submissions.
do {
    let shared = Shared()
    let record: @Sendable (Double) -> Void = { value in
        shared[number: "dispatchOrder"] = 10 * shared[number: "dispatchOrder"] + value
        if !Thread.isMainThread {
            shared[flag: "wrongDispatchThread"] = true
        }
    }
    DispatchQueue.main.async {
        record(1)
        DispatchQueue.main.async { record(3) }
    }
    DispatchQueue.main.async { record(2) }
    loop.run(until: Date(timeIntervalSinceNow: 0.1))
    check(shared[number: "dispatchOrder"] == 123, "main-queue work preserves FIFO order across drains")
    DispatchQueue.main.asyncAfter(deadline: .now() + .milliseconds(20)) { record(4) }
    let ran = loop.run(mode: .default, before: Date(timeIntervalSinceNow: 1))
    check(ran && shared[number: "dispatchOrder"] == 1234, "delayed main-queue work wakes a waiting run")
    check(!shared[flag: "wrongDispatchThread"], "main-queue work runs on the main thread")
}

print("checks:", checks)
