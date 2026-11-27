// SPDX-License-Identifier: Apache-2.0
// The Swift half of the interop program of toolchain/tests/test_stdlib.py, module STInterop:
// what the standard library and the Swift runtime do with Objective-C objects on the Nashi
// target, against the Objective-C runtime alone (no Foundation). It prints one line for every
// check that fails and, last, the number of checks it made, which the test states.

var checks = 0

func check(_ holds: Bool, _ what: String, line: UInt = #line) {
  checks += 1
  if !holds { print("FAILED (main.swift:\(line)): \(what)") }
}

func name(_ pointer: UnsafePointer<CChar>) -> String { String(cString: pointer) }

// ---------------------------------------------------- Swift classes as Objective-C classes

@objc(STDoubler) final class Doubler: NSObject, STNamed {
  static var live = 0
  var factor = 2
  var label = "doubler"
  override init() { super.init(); Doubler.live += 1 }
  deinit { Doubler.live -= 1 }
  @objc func twice(_ value: Int) -> Int { value * factor }
  @objc func nameLength() -> Int { label.utf8.count }
  @objc func partner() -> Doubler { let made = Doubler(); made.factor = factor + 1; return made }
  @objc func joined(_ other: Doubler) -> Doubler { let made = Doubler(); made.factor = factor * other.factor; return made }
}

class Mangled: STCounter {
  var extra = [1, 2, 3]
  override func add(_ amount: Int) -> Int { super.add(amount * 10) + extra.count }
}

final class Generic<Value>: NSObject {
  var value: Value
  init(_ value: Value) { self.value = value; super.init() }
  @objc func twice(_ amount: Int) -> Int { amount * MemoryLayout<Value>.size }
}

final class Native {
  var number = 7
  @objc func twice(_ value: Int) -> Int { value * number }
}

@objc protocol Pinging {
  func ping() -> Int
  @objc optional func pong() -> Int
}

final class Pinger: Pinging {
  func ping() -> Int { 1 }
}

do {
  let pool = objc_autoreleasePoolPush()
  defer { objc_autoreleasePoolPop(pool) }
  let doubler = Doubler()
  check(name(STClassName(doubler)) == "STDoubler", "a class named with @objc has that name in the runtime")
  check(name(STSuperclassName(doubler)) == "NSObject", "its superclass is the root class")
  check(STResponds(doubler, "twice:") && !STResponds(doubler, "thrice:"), "it responds to its @objc method alone")
  check(STSendTwice(doubler, 21) == 42, "Objective-C calls the @objc method")
  check(STConformsToNamed(doubler) && STSendNameLength(doubler) == 7, "it conforms to the Objective-C protocol")
  let partner = STPerform(doubler, "partner") as? Doubler
  check(partner?.factor == 3, "performSelector: returns the object the method made")
  check((STPerformWith(doubler, "joined:", partner) as? Doubler)?.factor == 6, "performSelector:withObject: passes the argument")

  let made = STMakeByName("STDoubler")
  check(made is Doubler && (made as? Doubler)?.factor == 2 && (made as? Doubler)?.label == "doubler",
        "alloc and init sent by Objective-C run the Swift initializer")
  check(Doubler.live >= 3, "the three that are referenced are alive")
}
check(Doubler.live == 0, "all are deinitialized when the last reference and the autorelease pool are gone")

do {
  let mangled = Mangled(count: 5)!
  check(name(STClassName(mangled)) == "STInterop.Mangled", "a Swift class without a name of its own is named by module and class")
  check(name(STSuperclassName(mangled)) == "STCounter", "its superclass is the Objective-C class")
  check(mangled.count == 5 && mangled.add(2) == 28 && mangled.count == 25, "it overrides a method and calls super")
  let viaObjC = mangled.absorb(STCounter(count: 100))
  check(viaObjC === mangled && mangled.count == 125, "an inherited method works on it and returns it")
  check(STMakeByName("STInterop.Mangled") is Mangled && STMakeByName("_TtC9STInterop7Mangled") is Mangled,
        "it is found by that name and by its mangled name")
  check(STMakeByName("STInterop.Missing") == nil, "and a name no class has finds none")
}

do {
  let ints = Generic(1 as Int32), strings = Generic("text")
  check(STSendTwice(ints, 3) == 12 && STSendTwice(strings, 3) == 48, "classes of a generic class made at run time answer messages")
  check(name(STClassName(ints)) != name(STClassName(strings)), "each has a class of its own")
  check(name(STSuperclassName(strings)) == "NSObject" && STResponds(strings, "twice:"), "which the runtime knows")

  let native = Native()
  check(name(STSuperclassName(native)) == "_TtCs12_SwiftObject", "a class without an Objective-C ancestor has the root class of Swift")
  check(STSendTwice(native, 6) == 42 && STResponds(native, "twice:") && !STResponds(native, "count"), "and answers messages")
  check(STIsEqual(native, native) && !STIsEqual(native, Native()) && STHash(native) == STHash(native), "isEqual: and hash of that root class")
  check(STResponds(native, "retain") && STResponds(native, "isKindOfClass:"), "it has the methods of the root protocol")
}

// --------------------------------------------- Objective-C objects in Swift, AnyObject dispatch

do {
  let counter = STCounter(count: 1)!
  counter.increment()
  counter.count += 3
  check(counter.count == 5 && counter.add(4) == 9, "methods and a property of an Objective-C class")
  let object: AnyObject = counter
  check(object.add?(1) == 10, "a method found on AnyObject")
  check(object.twice?(1) == nil, "a method the object does not respond to is nil on AnyObject")
  check((Native() as AnyObject).twice?(3) == 21 && (Doubler() as AnyObject).twice?(3) == 6, "AnyObject dispatch to Swift classes")
  check(object.count == 10, "a property read through AnyObject")
  check(object is STCounter && !(object is Doubler) && (object as? STCounter) === counter, "dynamic casts of an Objective-C object")
  check("\(type(of: object))" == "STCounter" && "\(type(of: Mangled(count: 0)! as AnyObject))" == "Mangled", "dynamic types")
  let erased: Any = counter
  check((erased as? STCounter) === counter && (erased as AnyObject) === counter && !(erased is Native), "through Any")
  check(ObjectIdentifier(counter) == ObjectIdentifier(object) && ObjectIdentifier(counter) != ObjectIdentifier(STCounter()),
        "identity")

  check((STNamedCounter() as AnyObject) is STNamed && !(counter is STNamed), "a cast to an Objective-C protocol asks the runtime")
  check((Doubler() as AnyObject) is STNamed && ((Doubler() as AnyObject) as? STNamed)?.nameLength() == 7, "also for a Swift class")
  let pinger: AnyObject = Pinger()
  check((pinger as? Pinging)?.ping() == 1 && (pinger as? Pinging)?.pong?() == nil && !(counter is Pinging),
        "a protocol declared in Swift, with an optional requirement")
}

do {
  weak var weakCounter: STCounter?
  unowned let unownedNative: Native
  do {
    let counter = STCounter(count: 3)!
    weakCounter = counter
    STHold(counter)
    check(weakCounter?.count == 3, "a weak reference to an Objective-C object")
  }
  check(weakCounter != nil && (STHeld() as AnyObject) === weakCounter, "Objective-C keeps the object alive")
  STDrop()
  check(weakCounter == nil, "and the weak reference is nil once Objective-C lets go")

  let native = Native()
  unownedNative = native
  STHold(native)
  check(unownedNative.number == 7 && (STHeld() as AnyObject) === native, "a Swift object held by Objective-C")
  var holder: AnyObject? = Native()
  check(isKnownUniquelyReferenced(&holder), "a Swift object is known to be uniquely referenced")
  STHold(holder)
  check(!isKnownUniquelyReferenced(&holder), "and is not while Objective-C holds it too")
  STDrop()
  check(isKnownUniquelyReferenced(&holder), "and is again afterwards")
}

// ------------------------------------------------------------------- bridging entry points

struct Celsius: _ObjectiveCBridgeable, Equatable {
  var degrees: Int

  func _bridgeToObjectiveC() -> STCounter { STCounter(count: degrees)! }
  static func _forceBridgeFromObjectiveC(_ source: STCounter, result: inout Celsius?) { result = Celsius(degrees: source.count) }
  static func _conditionallyBridgeFromObjectiveC(_ source: STCounter, result: inout Celsius?) -> Bool {
    result = source.count < -273 ? nil : Celsius(degrees: source.count)
    return result != nil
  }
  static func _unconditionallyBridgeFromObjectiveC(_ source: STCounter?) -> Celsius { Celsius(degrees: source?.count ?? 0) }
}

struct Point: Hashable {
  var x: Int
  var y: Int
}

do {
  let object = Celsius(degrees: 21) as AnyObject
  check(name(STClassName(object)) == "STCounter" && (object as? STCounter)?.count == 21, "a bridgeable value becomes its class")
  check((object as? Celsius) == Celsius(degrees: 21), "and comes back from it")
  check((STCounter(count: -300)! as AnyObject) as? Celsius == nil, "a conditional bridge that fails is nil")
  check((STCounter(count: 30)! as AnyObject) as! Celsius == Celsius(degrees: 30), "a forced bridge")
  check(Doubler() as AnyObject as? Celsius == nil, "an object of another class does not bridge")
  let anyValue: Any = Celsius(degrees: 5)
  check(((anyValue as AnyObject) as? STCounter)?.count == 5, "through Any")

  let objects = [Celsius(degrees: 1), Celsius(degrees: 2)] as [AnyObject]
  check(objects.count == 2 && (objects[1] as? STCounter)?.count == 2, "an array of bridgeable values becomes an array of objects")
  check(objects as? [Celsius] == [Celsius(degrees: 1), Celsius(degrees: 2)], "and comes back")
  check(([STCounter(count: 1)!, Doubler()] as [AnyObject]) as? [Celsius] == nil, "unless an element does not bridge")
  let keyed = ["a": Celsius(degrees: 7)] as [String: AnyObject]
  check((keyed["a"] as? STCounter)?.count == 7 && (keyed as? [String: Celsius])?["a"]?.degrees == 7, "a dictionary of bridgeable values")

  let boxed = Point(x: 1, y: 2) as AnyObject
  check(name(STClassName(boxed)) == "__SwiftValue", "a value that is not bridgeable is boxed")
  check((boxed as? Point) == Point(x: 1, y: 2) && (boxed as? Celsius) == nil, "and comes back out of the box")
  check(STIsEqual(boxed, Point(x: 1, y: 2) as AnyObject) && !STIsEqual(boxed, Point(x: 2, y: 1) as AnyObject),
        "isEqual: of a box is the equality of the value")
  check(STHash(boxed) == STHash(Point(x: 1, y: 2) as AnyObject), "and equal values have equal hashes")
  let native = Native()
  check((native as AnyObject) === native && ((native as Any) as AnyObject) === native, "an object is bridged as itself")
}

print("checks:", checks)
