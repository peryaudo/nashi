// SPDX-License-Identifier: Apache-2.0
// Acceptance test 5 (PROMPT.md §9.1 M2): the tests of the test piece in MiniCombine.swift. Each
// check prints one line; the process traps when any check failed.

struct Checks {
    private(set) var total = 0
    private(set) var failed = 0

    mutating func expect(_ name: String, _ condition: Bool) {
        total += 1
        if !condition {
            failed += 1
        }
        print(condition ? "ok" : "FAILED", name)
    }
}

enum TestFailure: Error {
    case boom
}

func describe<Failure: Error>(_ completion: Subscribers.Completion<Failure>) -> String {
    switch completion {
    case .finished:
        return "finished"
    case .failure(let failure):
        return "failure(\(failure))"
    }
}

/// A subscriber that asks for a fixed number of values and never for more by itself.
final class CountingSubscriber: Subscriber {
    typealias Input = Int
    typealias Failure = Never

    let initial: Subscribers.Demand
    var subscription: (any Subscription)?
    var received: [Int] = []

    init(initial: Subscribers.Demand) {
        self.initial = initial
    }

    func receive(subscription: any Subscription) {
        self.subscription = subscription
        subscription.request(initial)
    }

    func receive(_ input: Int) -> Subscribers.Demand {
        received.append(input)
        return .none
    }

    func receive(completion: Subscribers.Completion<Never>) {}
}

var checks = Checks()

do {
    let subject = PassthroughSubject<Int, Never>()
    var received: [Int] = []
    let cancellable = subject.sink { received.append($0) }
    subject.send(1)
    subject.send(2)
    subject.send(3)
    checks.expect("sink receives the values in the order sent", received == [1, 2, 3])
    cancellable.cancel()
}

do {
    let subject = PassthroughSubject<Int, Never>()
    var received: [String] = []
    let cancellable = subject.map { $0 * 2 }.map { "v\($0)" }.sink { received.append($0) }
    subject.send(1)
    subject.send(21)
    checks.expect("map transforms each value, and maps chain", received == ["v2", "v42"])
    cancellable.cancel()
}

do {
    let subject = PassthroughSubject<Int, Never>()
    var events: [String] = []
    let cancellable = subject.sink(
        receiveCompletion: { events.append(describe($0)) },
        receiveValue: { events.append("\($0)") }
    )
    subject.send(1)
    subject.send(completion: .finished)
    subject.send(2)
    subject.send(completion: .finished)
    checks.expect("completion arrives once and ends the values", events == ["1", "finished"])
    cancellable.cancel()
}

do {
    let subject = PassthroughSubject<Int, TestFailure>()
    var events: [String] = []
    let cancellable = subject.map { $0 + 1 }.sink(
        receiveCompletion: { events.append(describe($0)) },
        receiveValue: { events.append("\($0)") }
    )
    subject.send(1)
    subject.send(completion: .failure(.boom))
    checks.expect("a failure passes through map", events == ["2", "failure(boom)"])
    cancellable.cancel()
}

do {
    let subject = PassthroughSubject<Int, Never>()
    var received: [Int] = []
    let cancellable = subject.sink { received.append($0) }
    subject.send(1)
    cancellable.cancel()
    subject.send(2)
    checks.expect("cancel stops the values", received == [1])
}

do {
    let subject = PassthroughSubject<Int, Never>()
    var received: [Int] = []
    var cancellable: AnyCancellable? = subject.sink { received.append($0) }
    subject.send(1)
    checks.expect("a held AnyCancellable keeps the subscription", received == [1] && cancellable != nil)
    cancellable = nil
    subject.send(2)
    checks.expect("releasing the AnyCancellable cancels", received == [1])
}

do {
    let subject = PassthroughSubject<Int, Never>()
    var received: [Int] = []
    var bag = Set<AnyCancellable>()
    subject.sink { received.append($0) }.store(in: &bag)
    subject.map { -$0 }.sink { received.append($0) }.store(in: &bag)
    subject.send(5)
    checks.expect("store(in:) keeps two subscriptions alive", received == [5, -5] && bag.count == 2)
    bag.removeAll()
    subject.send(6)
    checks.expect("emptying the set cancels them", received == [5, -5])
}

do {
    var calls = 0
    var cancellable: AnyCancellable? = AnyCancellable { calls += 1 }
    cancellable?.cancel()
    cancellable?.cancel()
    cancellable = nil
    checks.expect("AnyCancellable runs its closure once", calls == 1 && cancellable == nil)
}

do {
    let subject = PassthroughSubject<Int, Never>()
    let subscriber = CountingSubscriber(initial: .max(2))
    subject.subscribe(subscriber)
    subject.send(1)
    subject.send(2)
    subject.send(3)
    checks.expect("values beyond the demand are dropped", subscriber.received == [1, 2])
    subscriber.subscription?.request(.max(1))
    subject.send(4)
    subject.send(5)
    checks.expect("a later request lets one more value through", subscriber.received == [1, 2, 4])
    subscriber.subscription?.cancel()
    subscriber.subscription = nil
}

do {
    let subject = PassthroughSubject<Int, TestFailure>()
    subject.send(completion: .failure(.boom))
    var events: [String] = []
    let cancellable = subject.sink(
        receiveCompletion: { events.append(describe($0)) },
        receiveValue: { events.append("\($0)") }
    )
    subject.send(1)
    checks.expect("a late subscriber gets the completion at once", events == ["failure(boom)"])
    cancellable.cancel()
}

do {
    let three = Subscribers.Demand.max(1) + .max(2)
    let unlimited = Subscribers.Demand.unlimited + .max(1)
    let saturated = Subscribers.Demand.max(Int.max) + .max(1)
    checks.expect(
        "demands add up, and stay unlimited",
        three == .max(3) && three.max == 3 && unlimited == .unlimited && unlimited.max == nil && saturated == .unlimited
    )
}

print("\(checks.total) checks, \(checks.failed) failed")
if checks.failed > 0 {
    fatalError("\(checks.failed) checks failed")
}
