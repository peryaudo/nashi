// SPDX-License-Identifier: Apache-2.0
// The program Notifications: what the probes of Foundation/NotificationCenter do not observe of
// the center and of the two notification types on the Nashi target
// (docs/spec/Foundation/NotificationCenter.md, "Not probed"): which converted values count as
// one sender, a notification posted as a value held in a variable, a subclass of NSNotification,
// dictionaries of several entries, a post from a second thread, registrations changed from two
// threads at once, a block that is released while its registration is removed, and that the
// center loads no weak reference under its lock. Without an
// argument it prints one line for every check that fails and, last, the number of checks made,
// which the test states. With "queue" it checks a nested post on a serial queue.

import Foundation

nonisolated(unsafe) var checks = 0

func check(_ holds: Bool, _ what: String, line: Int = #line) {
    checks += 1
    if !holds {
        print("main.swift:\(line): \(what)")
    }
}

final class Count: @unchecked Sendable {
    var calls = 0
    var names: [String] = []
}

final class Receiver: NSObject {
    var received: [NSNotification] = []
    @objc func take(_ note: NSNotification) { received.append(note) }
}

if CommandLine.arguments.dropFirst().first == "queue" {
    let queue = OperationQueue()
    queue.maxConcurrentOperationCount = 1
    let center = NotificationCenter()
    let outer = Notification.Name("test.outer")
    let inner = Notification.Name("test.inner")
    let log = Count()
    let token = center.addObserver(forName: nil, object: nil, queue: queue) { note in
        log.names.append(note.name.rawValue)
        if OperationQueue.current === queue { log.calls += 1 }
        if note.name == outer {
            center.post(name: inner, object: nil)
            log.names.append("returned")
        }
    }
    center.post(name: outer, object: nil)
    check(log.names == [outer.rawValue, inner.rawValue, "returned"], "both deliveries finish in nesting order")
    check(log.calls == 2, "the queue runs both blocks")
    center.removeObserver(token)
    center.post(name: outer, object: nil)
    queue.waitUntilAllOperationsAreFinished()
    check(log.names.count == 3, "the queue receives nothing after removal")
    print("checks: \(checks)")
    exit(0)
}

/// How many of the posts of `senders` reach a block registered with `registered`.
func reached(_ registered: Any, _ senders: [Any]) -> [Int] {
    let center = NotificationCenter()
    let name = Notification.Name("test.sender")
    let count = Count()
    let token = center.addObserver(forName: name, object: registered, queue: nil) { _ in count.calls += 1 }
    defer { center.removeObserver(token) }
    return senders.map { sender in
        let before = count.calls
        center.post(name: name, object: sender)
        return count.calls - before
    }
}

func built(_ text: String) -> String {
    // Reversing twice can give back the original string and its storage.
    String(decoding: Array(text.utf8), as: UTF8.self)
}

// Senders that are values: an integer is one sender with an equal one of its type when it fits
// in 56 bits, a string when it is ASCII of at most 7 characters, or of at most 9 or 11 of the
// two alphabets. Longer strings may share backing storage.
let limit = 1 << 55
check(reached(1000, [1000, Int("1000")!, 1001]) == [1, 1, 0], "an integer sender")
check(reached(-limit, [-limit, -limit - 1]) == [1, 0], "the least integer held in a pointer")
check(reached(limit - 1, [limit - 1]) == [1], "the greatest integer held in a pointer")
check(reached(limit, [limit]) == [0], "the first integer beyond it")
check(reached(7, [Int8(7), 7.0, true]) == [0, 0, 0], "an integer of another type, a double and a Boolean")
check(reached(1.5, [1.5]) == [0], "a double sender")
check(reached(true, [true, false]) == [1, 0], "a Boolean sender is one object")
check(reached("abc.xyz", [built("abc.xyz"), "abc.xyZ"]) == [1, 0], "seven characters")
check(reached("abc!xyz?", [built("abc!xyz?")]) == [0], "eight characters outside the alphabet")
check(reached("eilot/HYX", [built("eilot/HYX")]) == [1], "nine characters of the alphabet of 64")
check(reached("eilot/HYXe", [built("eilot/HYXe")]) == [0], "ten characters of which one is outside the alphabet of 32")
check(reached("eilotrm.403", [built("eilotrm.403")]) == [1], "eleven characters of the alphabet of 32")
check(reached("eilotrm.4031", [built("eilotrm.4031")]) == [0], "twelve characters")
check(reached("\u{E9}", [built("\u{E9}")]) == [0], "a short string that is not ASCII")
check(reached("", [built("")]) == [1], "the empty string")

let literal = "a long literal string sender"
let heldLiteral = literal as AnyObject
let rebuilt = built(literal)
check(rebuilt == literal, "the rebuilt sender has the same text")
check(reached(heldLiteral, [literal, rebuilt]) == [1, 0], "shared and separate storage for equal senders")
let original = Notification(name: Notification.Name("a"), object: heldLiteral)
check(original == Notification(name: original.name, object: literal), "the same literal storage in two notifications")
check(original != Notification(name: original.name, object: rebuilt), "separate storage in two notifications")

// No caller holds the literal's temporary bridge (A-P17). The same filter applies to removal.
do {
    let center = NotificationCenter()
    let receiver = Receiver()
    let name = Notification.Name("test.stringStorage")
    let text = "a string registered directly"
    let separate = built(text)
    center.addObserver(receiver, selector: #selector(Receiver.take(_:)), name: name, object: text)
    autoreleasepool {}
    center.removeObserver(receiver, name: name, object: separate)
    center.post(name: name, object: text)
    check(receiver.received.count == 1, "separate storage did not remove the registration")
    center.post(name: name, object: separate)
    check(receiver.received.count == 1, "separate storage does not match the registration")
    center.post(name: name, object: text)
    check(receiver.received.count == 2, "the shared storage matches twice after registration")
    center.removeObserver(receiver, name: name, object: text)
    center.post(name: name, object: text)
    check(receiver.received.count == 2, "the original string removes the selector registration")
}
do {
    let center = NotificationCenter()
    weak var storage: AnyObject?
    let token = autoreleasepool {
        let text = built("a string with allocated storage")
        let object = text as AnyObject
        storage = object
        check(storage === (text as AnyObject), "the native string bridges to its own storage")
        return center.addObserver(forName: nil, object: text, queue: nil) { _ in }
    }
    check(storage == nil, "a registration does not retain native string storage")
    center.removeObserver(token)
}

// The same rule in the equality of two values and of two objects.
let plain = Notification.Name("test.plain")
check(Notification(name: plain, object: 1000) == Notification(name: plain, object: Int("1000")!), "== with equal integers")
check(Notification(name: plain, object: limit) != Notification(name: plain, object: limit), "== with integers beyond the pointer")
check(NSNotification(name: plain, object: "abc").isEqual(NSNotification(name: plain, object: built("abc"))), "isEqual with short strings")
check(!NSNotification(name: plain, object: NSObject()).isEqual(NSNotification(name: plain, object: NSObject())), "isEqual with two objects")
check(!NSNotification(name: plain, object: nil).isEqual(NSObject()), "isEqual with an object of another class")
check(!NSNotification(name: plain, object: nil).isEqual(nil), "isEqual with nothing")

// Dictionaries of several entries, and names that differ only in their code units.
let several: [AnyHashable: Any] = ["a": 1, "b": "two", 3: [1, 2]]
check(NSNotification(name: plain, object: nil, userInfo: several).isEqual(NSNotification(name: plain, object: nil, userInfo: several)), "equal dictionaries")
check(!NSNotification(name: plain, object: nil, userInfo: several).isEqual(NSNotification(name: plain, object: nil, userInfo: ["a": 1, "b": "two", 4: [1, 2]])), "another key")
check(!NSNotification(name: plain, object: nil, userInfo: several).isEqual(NSNotification(name: plain, object: nil, userInfo: ["a": 1, "b": "two"])), "fewer entries")
check(Notification(name: plain, userInfo: several) == Notification(name: plain, userInfo: several), "== with equal dictionaries")
check(Notification(name: plain, userInfo: several).hashValue == Notification(name: plain, userInfo: ["a": 0, "b": 0, 3: 0]).hashValue, "the hash of the keys")
let composed = Notification.Name("\u{E9}"), decomposed = Notification.Name("e\u{301}")
check(Notification(name: composed) == Notification(name: decomposed), "== of equivalent names")
check(Notification(name: composed, userInfo: [:]) != Notification(name: decomposed, userInfo: [:]), "== of equivalent names with dictionaries")
check(!NSNotification(name: composed, object: nil).isEqual(NSNotification(name: decomposed, object: nil)), "isEqual of equivalent names")
check(NSNotification(name: plain, object: nil).hash == NSNotification(name: plain, object: 1, userInfo: several).hash, "the hash of the name")

// The conversions: a new object each time, the three fields kept, and the object as one object.
let large = NSNotification(name: plain, object: Int.max, userInfo: nil)
check((large.object as AnyObject) === (large.object as AnyObject), "the object of an NSNotification is one object")
check(large.object as? Int == Int.max, "and converts back")
check(((large as Notification) as NSNotification) !== large, "a round trip makes a new object")
check((large as Notification).object as? Int == Int.max, "the value has the object")
let none = Notification._unconditionallyBridgeFromObjectiveC(nil)
check(none.name.rawValue == "" && none.object == nil && none.userInfo == nil, "the value for no object")
var converted: Notification?
check(Notification._conditionallyBridgeFromObjectiveC(large, result: &converted) && converted?.name == plain, "the conditional conversion")
converted = nil
Notification._forceBridgeFromObjectiveC(large, result: &converted)
check(converted?.name == plain, "the forced conversion")
check(AnyHashable(large) == AnyHashable(large as Notification) && AnyHashable(large).base is Notification, "an NSNotification as a key")

// Supply the keys from Foundation/NSCoding y10_archive_notification independently of
// NSNotification.encode(with:), so a spelling error shared by both methods cannot round-trip.
do {
    let writer = NSKeyedArchiver(requiringSecureCoding: false)
    writer.encode(plain.rawValue, forKey: "NS.name")
    writer.encode("sender", forKey: "NS.object")
    writer.encode(["count": 4], forKey: "NS.userinfo")
    let reader = try NSKeyedUnarchiver(forReadingFrom: writer.encodedData)
    reader.requiresSecureCoding = false
    let decoded = NSNotification(coder: reader)
    reader.finishDecoding()
    check(reader.error == nil && decoded?.name == plain, "decoded notification name")
    check(decoded?.object as? String == "sender", "decoded notification sender")
    check(decoded?.userInfo?["count"] as? Int == 4, "decoded notification dictionary")
}

// A posted object reaches a method as itself when it is written as a conversion in the call;
// a value held in a variable, or changed, is converted to a new object by the caller.
do {
    let center = NotificationCenter()
    let receiver = Receiver()
    center.addObserver(receiver, selector: #selector(Receiver.take(_:)), name: plain, object: nil)
    let posted = NSNotification(name: plain, object: nil, userInfo: ["k": 1])
    center.post(posted as Notification)
    let held = posted as Notification
    center.post(held)
    var changed = posted as Notification
    changed.userInfo = ["k": 2]
    center.post(changed)
    check(receiver.received.count == 3, "three posts")
    if receiver.received.count == 3 {
        check(receiver.received[0] === posted, "the object written in the call")
        check(receiver.received[1] !== posted && receiver.received[1].isEqual(posted), "the value held in a variable")
        check(receiver.received[2] !== posted && receiver.received[2].userInfo?["k"] as? Int == 2, "the changed value")
    }
    center.removeObserver(receiver)
}

// A subclass with a field of its own: posted as itself, described as the root class does.
final class Tagged: NSNotification {
    let tag = 42
    override var name: NSNotification.Name { NSNotification.Name("test.tagged") }
}
do {
    let center = NotificationCenter()
    let receiver = Receiver()
    center.addObserver(receiver, selector: #selector(Receiver.take(_:)), name: NSNotification.Name("test.tagged"), object: nil)
    let tagged = Tagged(name: plain, object: nil, userInfo: nil)
    center.post(tagged as Notification)
    check((receiver.received.first as? Tagged)?.tag == 42, "a subclass is delivered by the name it answers")
    check(tagged.description.hasPrefix("<") && tagged.description.contains("Tagged: 0x"), "the description of a subclass: \(tagged.description)")
    check(tagged.copy() as AnyObject === tagged, "the copy of a subclass")
    center.removeObserver(receiver)
}

// The descriptions.
func withoutAddress(_ text: String) -> String {
    var parts = text.split(separator: " ", omittingEmptySubsequences: false).map(String.init)
    if parts.count > 1, parts[1].hasPrefix("0x") {
        parts[1] = "0x"
    }
    return parts.joined(separator: " ")
}
check(withoutAddress(NSNotification(name: plain, object: nil).description) == "NSConcreteNotification 0x {name = test.plain}", "the description of a name")
check(withoutAddress(NSNotification(name: plain, object: 7, userInfo: [3: "x"]).debugDescription) == "NSConcreteNotification 0x {name = test.plain; object = 7; userInfo = {\n    3 = x;\n}}",
      "the description of three fields")
check(Notification(name: plain, object: nil, userInfo: [:]).description == "name = test.plain, object = nil, userInfo = Optional([:])", "the description of a value")
check(Mirror(reflecting: Notification(name: plain, object: 1)).children.map { $0.label ?? "" } == ["name", "object"], "the mirror")

// Removal: by name and object for an observer, by the token alone for a block.
do {
    let center = NotificationCenter(), other = NotificationCenter()
    let receiver = Receiver()
    let sender = NSObject()
    let second = Notification.Name("test.second")
    center.addObserver(receiver, selector: #selector(Receiver.take(_:)), name: plain, object: sender)
    center.addObserver(receiver, selector: #selector(Receiver.take(_:)), name: second, object: nil)
    other.addObserver(receiver, selector: #selector(Receiver.take(_:)), name: plain, object: nil)
    center.removeObserver(receiver, name: second, object: sender)
    center.removeObserver(receiver, name: plain, object: NSObject())
    center.post(name: plain, object: sender)
    center.post(name: second, object: sender)
    check(receiver.received.count == 2, "removals that match nothing")
    center.removeObserver(receiver, name: nil, object: sender)
    center.post(name: plain, object: sender)
    center.post(name: second, object: sender)
    check(receiver.received.count == 3, "a removal by the object alone")
    center.removeObserver(receiver)
    center.post(name: second, object: nil)
    other.post(name: plain, object: nil)
    check(receiver.received.count == 4, "a removal leaves the registrations of another center")
    other.removeObserver(receiver)
}

// A block that is released by its removal may use the center while it is: the lock is free.
final class PostsAtTheEnd: @unchecked Sendable {
    let center: NotificationCenter
    let count: Count
    init(_ center: NotificationCenter, _ count: Count) { (self.center, self.count) = (center, count) }
    deinit {
        center.post(name: Notification.Name("test.end"), object: nil)
        count.names.append("released")
    }
}
do {
    let center = NotificationCenter()
    let count = Count()
    let end = center.addObserver(forName: Notification.Name("test.end"), object: nil, queue: nil) { _ in count.calls += 1 }
    var held: PostsAtTheEnd? = PostsAtTheEnd(center, count)
    let token = center.addObserver(forName: plain, object: nil, queue: nil) { [held] _ in _ = held }
    held = nil
    check(count.names.isEmpty, "the block is held while it is registered")
    NotificationCenter().removeObserver(token, name: Notification.Name("test.other"), object: NSObject())
    check(count.names == ["released"] && count.calls == 1, "the block is released by the removal on another center, outside the lock")
    center.removeObserver(token)
    center.removeObserver(end)
}

// A post from a second thread calls the block on that thread, and registrations made and
// removed on two threads at once leave the center as it was.
final class Body {
    let run: @Sendable () -> Void
    init(_ run: @escaping @Sendable () -> Void) { self.run = run }
}

func start(_ body: @escaping @Sendable () -> Void) -> pthread_t {
    var thread = pthread_t()
    let status = pthread_create(&thread, nil, { context in
        Unmanaged<Body>.fromOpaque(context!).takeRetainedValue().run()
        return nil
    }, Unmanaged.passRetained(Body(body)).toOpaque())
    precondition(status == 0)
    return thread
}

final class Threads: @unchecked Sendable {
    let center = NotificationCenter()
    let count = Count()
    var poster: pthread_t?
    var receiver: pthread_t?
}
do {
    let threads = Threads()
    let token = threads.center.addObserver(forName: plain, object: nil, queue: nil) { _ in threads.receiver = pthread_self() }
    pthread_join(start {
        threads.poster = pthread_self()
        threads.center.post(name: plain, object: nil)
    }, nil)
    check(threads.poster != nil && threads.receiver.map { pthread_equal($0, threads.poster!) != 0 } == true, "the block runs on the posting thread")
    check(threads.receiver.map { pthread_equal($0, pthread_self()) == 0 } == true, "which is not the main thread")
    threads.center.removeObserver(token)
    let busy = Notification.Name("test.busy")
    let workers = (0..<4).map { _ in
        start {
            for _ in 0..<500 {
                let made = threads.center.addObserver(forName: busy, object: nil, queue: nil) { _ in }
                threads.center.post(name: busy, object: nil)
                threads.center.removeObserver(made)
            }
        }
    }
    workers.forEach { pthread_join($0, nil) }
    let last = threads.center.addObserver(forName: busy, object: nil, queue: nil) { _ in threads.count.calls += 1 }
    threads.center.post(name: busy, object: nil)
    check(threads.count.calls == 1, "the center after registrations from four threads")
    threads.center.removeObserver(last)
}

// The center loads no weak reference while it holds its lock, since the load may end the
// object, and its deinit may call the center. At each load of a weak reference to the witness
// (manual.m), the loading thread waits until a second thread has registered with the same
// center, which it can do only while no thread holds the lock. The loading thread holds the
// lock of one of the runtime's side tables, which on x86_64 the end of any object takes: the
// second thread ends none while it waits.
let mainThread = pthread_self()
/// An observer the runtime does not count in its side tables: a Swift object.
final class Uncounted {}
final class WeakLoads: @unchecked Sendable {
    let center = NotificationCenter()
    /// The center, for the second thread to call without retaining it.
    let unretained: Unmanaged<NotificationCenter>
    let observer = Uncounted()
    let name = Notification.Name("test.helper")
    let selector = #selector(NSObject.isEqual(_:))
    let lock = UnsafeMutablePointer<pthread_mutex_t>.allocate(capacity: 1)
    let changed = UnsafeMutablePointer<pthread_cond_t>.allocate(capacity: 1)
    // Read and written with lock held.
    var requested = 0
    var registered = 0
    var settled = 0
    var ready = false
    var stopping = false
    var helper = pthread_t()
    var loads = 0
    var probing = true

    init() {
        unretained = Unmanaged.passUnretained(center)
        pthread_mutex_init(lock, nil)
        pthread_cond_init(changed, nil)
        // The second thread ends the object that started it before it is ready.
        helper = start { self.register() }
        pthread_mutex_lock(lock)
        while !ready {
            pthread_cond_wait(changed, lock)
        }
        pthread_mutex_unlock(lock)
        // Room for the second thread's registrations, which then end no old storage of the center.
        for _ in 0..<1024 {
            center.addObserver(observer, selector: selector, name: name, object: nil)
        }
        center.removeObserver(observer)
    }

    /// The second thread: one registration with the center for each request.
    func register() {
        pthread_mutex_lock(lock)
        ready = true
        pthread_cond_broadcast(changed)
        pthread_mutex_unlock(lock)
        var made = 0
        while true {
            pthread_mutex_lock(lock)
            while requested == made && !stopping {
                pthread_cond_wait(changed, lock)
            }
            let done = requested == made
            pthread_mutex_unlock(lock)
            if done {
                return
            }
            unretained._withUnsafeGuaranteedRef { $0.addObserver(observer, selector: selector, name: name, object: nil) }
            made += 1
            pthread_mutex_lock(lock)
            registered = made
            pthread_cond_broadcast(changed)
            pthread_mutex_unlock(lock)
        }
    }

    func loaded() {
        guard probing, pthread_equal(pthread_self(), mainThread) != 0 else {
            return
        }
        loads += 1
        pthread_mutex_lock(lock)
        requested += 1
        pthread_cond_broadcast(changed)
        while registered < requested {
            pthread_cond_wait(changed, lock)
        }
        pthread_mutex_unlock(lock)
    }

    /// The loads since the last call and how many registrations the second thread made on the
    /// same center while they were made.
    func settle() -> (loads: Int, registered: Int) {
        pthread_mutex_lock(lock)
        defer {
            (loads, settled) = (0, registered)
            pthread_mutex_unlock(lock)
        }
        return (loads, registered - settled)
    }

    func finish() {
        probing = false
        center.removeObserver(observer)
        pthread_mutex_lock(lock)
        stopping = true
        pthread_cond_broadcast(changed)
        pthread_mutex_unlock(lock)
        pthread_join(helper, nil)
    }
}
nonisolated(unsafe) var weakLoads: WeakLoads?
do {
    let weak = WeakLoads()
    let witness = NTWeakLoadWitness()
    weakLoads = weak
    NTWeakLoadHook = { weakLoads?.loaded() }
    let watched = Notification.Name("test.watched")
    let receiver = Receiver()

    weak.center.addObserver(witness, selector: #selector(NSObject.isEqual(_:)), name: Notification.Name("test.unwatched"), object: nil)
    weak.center.post(name: watched, object: nil)
    var settled = weak.settle()
    check(settled.loads > 0 && settled.registered == settled.loads, "a post loads the observer outside the lock: \(settled)")

    weak.center.removeObserver(witness, name: Notification.Name("test.unwatched"), object: nil)
    settled = weak.settle()
    check(settled.loads > 0 && settled.registered == settled.loads, "a removal loads the observer outside the lock: \(settled)")

    let token = weak.center.addObserver(forName: watched, object: witness, queue: nil) { _ in }
    weak.center.post(name: watched, object: NSObject())
    settled = weak.settle()
    check(settled.loads > 0 && settled.registered == settled.loads, "a post loads the sender outside the lock: \(settled)")

    weak.center.addObserver(receiver, selector: #selector(Receiver.take(_:)), name: watched, object: witness)
    weak.center.removeObserver(receiver, name: nil, object: witness)
    settled = weak.settle()
    check(settled.loads > 0 && settled.registered == settled.loads, "a removal by the object loads the sender outside the lock: \(settled)")

    weak.center.removeObserver(token)
    NTWeakLoadHook = nil
    weak.finish()
}

print("checks: \(checks)")
