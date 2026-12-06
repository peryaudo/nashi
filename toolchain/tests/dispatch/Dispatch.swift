// SPDX-License-Identifier: Apache-2.0
//
// A program of the Swift overlay of libdispatch on the Nashi target: a block on a serial
// queue, asyncAfter, a group, a semaphore, a work item, DispatchTime, the identity of the main
// queue, and the main queue, which dispatchMain drains. Every line it prints depends on what
// libdispatch did, never on how long it took; test_dispatch.py holds it to Dispatch.expected.

import Dispatch
import Glibc

func say(_ line: String) {
    print(line)
    fflush(stdout)
}

// A serial queue runs its blocks one at a time in the order they were submitted.
let serial = DispatchQueue(label: "nashi.serial")
var order: [Int] = []
for index in 0..<5 {
    serial.async { order.append(index) }
}
serial.sync { order.append(5) }
say("serial: \(order)")
say("serial label: \(serial.label)")

// asyncAfter: the later deadline runs later, and neither before its deadline.
let start = DispatchTime.now()
var after: [String] = []
let afterDone = DispatchSemaphore(value: 0)
serial.asyncAfter(deadline: start + .milliseconds(80)) {
    after.append("80 ms, waited at least: \(DispatchTime.now().uptimeNanoseconds - start.uptimeNanoseconds >= 80_000_000)")
    afterDone.signal()
}
serial.asyncAfter(deadline: start + .milliseconds(20)) {
    after.append("20 ms, waited at least: \(DispatchTime.now().uptimeNanoseconds - start.uptimeNanoseconds >= 20_000_000)")
    afterDone.signal()
}
afterDone.wait()
afterDone.wait()
serial.sync {}
for line in after {
    say("asyncAfter: " + line)
}

// A group on a concurrent queue: wait returns once every block has left, and notify runs after them.
let concurrent = DispatchQueue(label: "nashi.concurrent", attributes: .concurrent)
let group = DispatchGroup()
let lock = DispatchSemaphore(value: 1)
var sum = 0
for value in 1...100 {
    concurrent.async(group: group) {
        lock.wait()
        sum += value
        lock.signal()
    }
}
group.enter()
concurrent.asyncAfter(deadline: .now() + .milliseconds(10)) {
    lock.wait()
    sum += 1000
    lock.signal()
    group.leave()
}
say("group wait: \(group.wait(timeout: .now() + .seconds(10)) == .success)")
say("group sum: \(sum)")
let notified = DispatchSemaphore(value: 0)
var notifiedSum = 0
group.notify(queue: serial) {
    notifiedSum = sum
    notified.signal()
}
notified.wait()
say("group notify: \(notifiedSum)")

// A semaphore: a wait with nothing to take times out, one that is signalled from another queue returns.
let semaphore = DispatchSemaphore(value: 0)
say("semaphore empty: \(semaphore.wait(timeout: .now() + .milliseconds(10)) == .timedOut)")
concurrent.async { semaphore.signal() }
say("semaphore signalled: \(semaphore.wait(timeout: .now() + .seconds(10)) == .success)")
say("semaphore woke a waiter: \(DispatchSemaphore(value: 0).signal())")

// A work item: performed on a queue and waited for; one cancelled before it runs is not performed.
var performed: [String] = []
let item = DispatchWorkItem { performed.append("item") }
serial.async(execute: item)
item.wait()
let cancelled = DispatchWorkItem { performed.append("cancelled") }
cancelled.cancel()
serial.async(execute: cancelled)
serial.sync {}
say("work items: \(performed), cancelled: \(cancelled.isCancelled), first cancelled: \(item.isCancelled)")

// DispatchTime: arithmetic in nanoseconds, the order of times, and the distant future.
let base = DispatchTime(uptimeNanoseconds: 1_000)
say("time plus 1 ms: \((base + .milliseconds(1)).uptimeNanoseconds)")
say("time plus 0.5 s: \((base + 0.5).uptimeNanoseconds)")
say("time minus 1 us: \((base - .microseconds(1)).uptimeNanoseconds)")
say("time order: \(base < base + .nanoseconds(1)), \(DispatchTime.now() < .distantFuture)")
say("interval equality: \(DispatchTimeInterval.seconds(1) == .milliseconds(1000))")

// The main queue is one object: reads at the top level and inside a block on another queue are the same one.
// firstRead and secondRead stay alive while they are compared, so a second wrapper could not take the address of the first.
let firstRead = DispatchQueue.main, secondRead = DispatchQueue.main
var readOnAnotherQueue: DispatchQueue? = nil
serial.sync { readOnAnotherQueue = DispatchQueue.main }
say("main queue identity: \(DispatchQueue.main === DispatchQueue.main), \(firstRead === secondRead), \(readOnAnotherQueue === firstRead)")
withExtendedLifetime((firstRead, secondRead, readOnAnotherQueue)) {}

// The main queue: blocks submitted to it run in order on the main thread once dispatchMain drains it.
for index in 0..<3 {
    DispatchQueue.main.async {
        dispatchPrecondition(condition: .onQueue(.main))
        say("main queue: \(index)")
    }
}
serial.async {
    dispatchPrecondition(condition: .notOnQueue(.main))
    DispatchQueue.main.async {
        say("main queue: from another queue")
        exit(0)
    }
}
dispatchMain()
