// SPDX-License-Identifier: Apache-2.0
// The Swift half of the tasks program of toolchain/tests/test_stdlib.py, module TKTasks: what
// Concurrency does with the Objective-C runtime on the Nashi target. It prints one line for
// every check that fails and, last, the number of checks it made, which the test states.

var checks = 0

func check(_ holds: Bool, _ what: String, line: UInt = #line) {
  checks += 1
  if !holds { print("FAILED (main.swift:\(line)): \(what)") }
}

// ------------------------------------------- every job runs inside an autorelease pool

// The jobs of the main actor run one after another, so the job before the suspension has
// ended, and its pool has been popped, when the job after it begins.
@MainActor func leaveInPool() async -> (Int, Int, Int) {
  let before = TKLive()
  TKLeaveInPool()
  let during = TKLive()
  await Task.yield()
  return (before, during, TKLive())
}

let (before, during, after) = await leaveInPool()
check(before == 0, "no tracked object is alive at the start")
check(during == 1, "an autoreleased object is alive until the end of the job that made it")
check(after == 0, "the pool of a job is popped when the job ends")

// --------------------------------- Objective-C objects in tasks, across threads

func sum(of count: Int) async -> Int {
  await withTaskGroup(of: Int.self) { group in
    for index in 1...count {
      let tracked = TKTracked()
      tracked.value = index
      group.addTask { await Task.yield(); return tracked.value }
    }
    var total = 0
    for await value in group { total += value }
    return total
  }
}

check(await sum(of: 100) == 5050, "tasks read the Objective-C objects they captured")
check(TKLive() == 0, "an Objective-C object a task captured is released with the task")

// ------------------------------- a completion handler of Objective-C, awaited by Swift

let worker = TKWorker()
check(await worker.triple(of: 14) == 42, "Swift awaits a method of Objective-C that answers through a completion handler")
let made = await worker.tracked(withValue: 7)
check(made.value == 7 && TKLive() == 1, "the object a completion handler hands over is kept for the caller")
let all = await withTaskGroup(of: Int.self) { group in
  for index in 1...20 { group.addTask { await TKWorker().triple(of: index) } }
  var total = 0
  for await value in group { total += value }
  return total
}
check(all == 630, "twenty calls wait for their handlers at once")

// ------------------------------- an async method of Swift, called by Objective-C

actor Squares {
  var asked = 0
  func square(_ value: Int) -> Int { asked += 1; return value * value }
}

@objc(TKSquarer) final class Squarer: NSObject, @unchecked Sendable {
  let squares = Squares()
  @objc func square(of value: Int) async -> Int {
    await Task.yield()
    return await squares.square(value)
  }
}

// The caller blocks its thread until the handler has run, so it must not be a thread that
// the tasks need: the thread of the main actor is left alone.
func squareThroughObjectiveC(_ squarer: Squarer, _ value: Int) async -> Int {
  await Task.detached { TKCallSquare(squarer, value) }.value
}

let squarer = Squarer()
check(await squareThroughObjectiveC(squarer, 12) == 144,
      "Objective-C calls an async method of Swift and is answered through its completion handler")
check(await squarer.squares.asked == 1, "the async method ran once")

// ------------------------------- an actor is an object of the Objective-C runtime

let name = String(cString: TKClassName(squarer.squares))
check(name.contains("Squares"), "the class of an actor is registered with the Objective-C runtime")

print("checks: \(checks)")
