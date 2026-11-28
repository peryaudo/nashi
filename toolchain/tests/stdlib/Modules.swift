// SPDX-License-Identifier: Apache-2.0
// A program of the modules of the standard library that a source asks for by name, for
// toolchain/tests/test_stdlib.py: Synchronization, Observation and RegexBuilder. What it prints
// does not depend on the platform; the test holds the output of the Nashi target and of the
// Linux host to Modules.expected.
import Observation
import RegexBuilder
import Synchronization

// ------------------------------------------------------------------------- Synchronization

final class Tally: Sendable {
  let total = Mutex(0)
  let calls = Atomic<Int>(0)
  func add(_ amount: Int) {
    total.withLock { $0 += amount }
    calls.add(1, ordering: .relaxed)
  }
}

let tally = Tally()
await withTaskGroup(of: Void.self) { group in
  for worker in 1...8 {
    group.addTask {
      for _ in 0..<1000 { tally.add(worker) }
    }
  }
}
print("mutex:", tally.total.withLock { $0 }, tally.total.withLockIfAvailable { $0 + 1 } ?? -1)
print("atomic:", tally.calls.load(ordering: .sequentiallyConsistent),
      tally.calls.compareExchange(expected: 8000, desired: 1, ordering: .sequentiallyConsistent),
      tally.calls.exchange(5, ordering: .acquiringAndReleasing))
let flag = Atomic<Bool>(false)
print("atomic flag:", flag.logicalOr(true, ordering: .relaxed), flag.load(ordering: .relaxed))

// ----------------------------------------------------------------------------- Observation

// What the macro of the module writes for a class, written out: the compiler here has no macros.
final class Model: Observable {
  private let registrar = ObservationRegistrar()
  private var storedCount = 0
  private var storedName = "none"
  var count: Int {
    get { registrar.access(self, keyPath: \.count); return storedCount }
    set { registrar.withMutation(of: self, keyPath: \.count) { storedCount = newValue } }
  }
  var name: String {
    get { registrar.access(self, keyPath: \.name); return storedName }
    set { registrar.withMutation(of: self, keyPath: \.name) { storedName = newValue } }
  }
}

let model = Model()
let changes = Mutex<[String]>([])
func track(_ label: String) -> Int {
  withObservationTracking { model.count } onChange: { changes.withLock { $0.append(label) } }
}
print("observed:", track("first"))
model.name = "other property"
print("after another property:", changes.withLock { $0 })
model.count = 7
model.count = 8
print("after two changes:", changes.withLock { $0 }, track("second"))
model.count = 9
print("tracked again:", changes.withLock { $0 }, model.name)

// ---------------------------------------------------------------------------- RegexBuilder

let entry = Regex {
  Capture { OneOrMore(.digit) } transform: { Int($0)! }
  "-"
  Capture { ChoiceOf { "nashi"; "linux" } }
  Optionally {
    ":"
    Capture { OneOrMore(.word) }
  }
}
for text in ["42-nashi:overlays", "7-linux", "7-darwin"] {
  if let match = text.wholeMatch(of: entry) {
    print("builder:", match.output.1 + 1, match.output.2, match.output.3 ?? "nothing")
  } else {
    print("builder: no match for", text)
  }
}
let word = Reference(Substring.self)
let doubled = Regex {
  Capture(as: word) { OneOrMore(.word) }
  " "
  word
}
print("reference:", "it is is so".firstMatch(of: doubled).map { String($0[word]) } ?? "none",
      "a1b22c333".matches(of: Regex { Repeat(.digit, 2...) }).map { String($0.output) })
