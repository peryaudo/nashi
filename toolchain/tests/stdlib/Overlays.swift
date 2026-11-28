// SPDX-License-Identifier: Apache-2.0
// A program of what the standard library of a target holds beside the core, for
// toolchain/tests/test_stdlib.py: `async` code (the module swiftc imports by itself), regex
// literals (the other one), and the overlay of the C library. What it prints does not depend on
// the platform. The test builds it for the Nashi target with the triple and nothing else, holds
// the compiler and the linker to no word of their own, and holds the output of the target and
// of the Linux host to Overlays.expected.
import Glibc

// ----------------------------------------------------------------------------- async code

actor Ledger {
  private var entries: [String: Int] = [:]
  func add(_ amount: Int, to name: String) -> Int {
    entries[name, default: 0] += amount
    return entries[name]!
  }
  var total: Int { entries.values.reduce(0, +) }
}

struct Refused: Error, Equatable { var amount: Int }

enum Trace {
  @TaskLocal static var label = "none"
}

func square(_ value: Int) async -> Int {
  await Task.yield()
  return value * value
}

func checked(_ amount: Int) async throws -> Int {
  if amount < 0 { throw Refused(amount: amount) }
  return amount
}

@MainActor func onTheMainActor() -> String {
  MainActor.assertIsolated()
  return "main actor"
}

let squares = await withTaskGroup(of: Int.self) { group in
  for value in 1...10 { group.addTask { await square(value) } }
  var total = 0
  for await value in group { total += value }
  return total
}
print("task group:", squares)

async let left = square(6)
async let right = square(8)
print("async let:", await left + right)

let ledger = Ledger()
await withTaskGroup(of: Void.self) { group in
  for index in 0..<50 { group.addTask { _ = await ledger.add(index, to: index % 2 == 0 ? "even" : "odd") } }
}
print("actor:", await ledger.total, await ledger.add(0, to: "even"), await ledger.add(0, to: "odd"))

do {
  _ = try await checked(-3)
  print("throwing: no error")
} catch let refused as Refused {
  print("throwing:", refused.amount, try await checked(4))
}

print("main actor:", await Task.detached { await onTheMainActor() }.value)
print("detached:", await Task.detached(priority: .background) { await square(12) }.value)

await Trace.$label.withValue("bound") {
  let inherited = await Task { Trace.label }.value
  let detached = await Task.detached { Trace.label }.value
  print("task local:", Trace.label, inherited, detached)
}

let resumed: Int = await withCheckedContinuation { continuation in
  Task.detached { continuation.resume(returning: await square(9)) }
}
print("continuation:", resumed)

let (stream, feed) = AsyncStream.makeStream(of: Int.self)
Task {
  for value in 1...5 { feed.yield(value * 11) }
  feed.finish()
}
var streamed: [Int] = []
for await value in stream { streamed.append(value) }
print("stream:", streamed)

let clock = ContinuousClock()
let started = clock.now
try await Task.sleep(for: .milliseconds(30))
let slept = clock.now - started
print("sleep:", slept >= .milliseconds(30), slept < .seconds(20))

let sleeper = Task {
  try await Task.sleep(for: .seconds(600))
  return "woke"
}
sleeper.cancel()
do {
  print("cancel:", try await sleeper.value)
} catch {
  print("cancel:", error is CancellationError, sleeper.isCancelled)
}

// ------------------------------------------------------------------------- regex literals

let line = "2026-11-27 nashi overlays=7 status=ok"
if let match = line.firstMatch(of: #/(\d{4})-(\d{2})-(\d{2})/#) {
  print("regex captures:", match.output.0, match.output.1, match.output.2, match.output.3)
}
if let match = try #/(?<key>[a-z]+)=(?<value>\d+)/#.firstMatch(in: line) {
  print("regex names:", match.output.key, Int(match.output.value)! + 1)
}
print("regex whole:", try #/[a-z]+/#.wholeMatch(in: "nashi") != nil, try #/[a-z]+/#.wholeMatch(in: "nashi7") != nil)
print("regex replace:", line.replacing(#/\s+/#, with: "|"))
print("regex split:", line.split(separator: #/[ =]/#).count, line.ranges(of: #/a/#).count)
print("regex flags:", "NASHI Nashi".matches(of: #/(?i)nashi/#).count, "naïve café".contains(#/\bcaf\w\b/#))
let compiled = try Regex("[a-z]+[0-9]")
print("regex at run time:", try compiled.firstMatch(in: "... abc1 ...") != nil, (try? Regex("(")) == nil)

// ---------------------------------------------------------- the overlay of the C library

print("strings:", strlen("overlay"), String(cString: strerror(ENOENT)))
errno = 0
let descriptor = open("/nonexistent/nashi/overlays", O_RDONLY)
print("errno:", descriptor, errno == ENOENT, POSIXErrorCode(rawValue: errno) == .ENOENT, POSIXErrorCode.EPERM.rawValue)
print("math:", cos(0.0), sqrt(2.25), fma(2.0, 3.0, 1.0), ceil(1.5), lgamma(1.0).1)
var now = timespec()
print("clock:", clock_gettime(CLOCK_MONOTONIC, &now), now.tv_sec >= 0, getpid() > 0)
let ignored = signal(SIGUSR1, SIG_IGN)
let restored = signal(SIGUSR1, SIG_DFL)
print("signals:", ignored == nil, unsafeBitCast(restored, to: Int.self) == unsafeBitCast(SIG_IGN, to: Int.self), SIG_DFL == nil)
print("semaphores:", sem_open("/nashi overlays: no such semaphore", 0) == SEM_FAILED, Int(bitPattern: SEM_FAILED))
print("environment:", setenv("NASHI_OVERLAYS", "set", 1), String(cString: getenv("NASHI_OVERLAYS")),
      (0...).lazy.prefix { environ[$0] != nil }.contains { String(cString: environ[$0]!) == "NASHI_OVERLAYS=set" })
print("files:", mode_t(0o040755) & S_IFMT == S_IFDIR, mode_t(0o040755) & S_IFMT == S_IFREG, fputs("", stdout) >= 0, fflush(stdout))
