// SPDX-License-Identifier: Apache-2.0
// The Swift half of the program Runtime: the module ObjectiveC used from Swift. It imports
// Foundation, as the compiler asks of a source that writes `@objc`, and uses nothing that
// Foundation adds. It prints one line for every check that fails and, last, the number of
// checks made, which the test states.

import Foundation
import Glibc

func check(_ holds: Bool, _ what: String, line: Int32 = #line) {
    RTCheck(holds ? 1 : 0, what, "main.swift", line)
}

/// The selector of a name that is no method of the program, which `#selector` cannot write.
func named(_ name: String) -> Selector {
    Selector(name)
}

func text(_ pointer: UnsafePointer<CChar>?) -> String {
    pointer.map { String(cString: $0) } ?? "<null>"
}

final class StoredValue: NSObject {
    let value: Int

    init(value: Int) {
        self.value = value
    }
}

check(StoredValue(value: 42).value == 42, "NSObject subclass initializers can omit super.init()")

@objc(RTSample) class Sample: NSObject {
    var value = 0

    @objc func ping() { value += 1 }
    @objc func echo(_ other: Sample) -> Sample { value += other.value; return other }
    @objc func join(_ first: Sample, _ second: Sample) -> Sample { value = first.value * second.value; return self }
    @objc func isPositive() -> Bool { value > 0 }
    @objc dynamic func name() -> Sample { self }
}

final class Keyed: NSObject {
    let key: Int
    init(_ key: Int) { self.key = key }
    override func isEqual(_ object: Any?) -> Bool { (object as? Keyed)?.key == key }
    override var hash: Int { key }
}

// ------------------------------------------------------------------------------- Selector

do {
    let ping = #selector(Sample.ping)
    check(ping == named("ping") && ping == sel_registerName("ping") && ping != #selector(Sample.echo(_:)), "#selector is the registered selector")
    check(ping.description == "ping" && "\(#selector(Sample.join(_:_:)))" == "join::", "a selector is described by its name")
    let echoName = "echo:"
    let literal = Selector(stringLiteral: echoName)
    check(literal == #selector(Sample.echo(_:)) && literal == named("echo:"), "a selector from a string literal")
    check(Set([ping, named("ping"), literal]).count == 2 && ping.hashValue == named("ping").hashValue, "selectors hash as they compare")
    check(text(sel_getName(ping)) == "ping" && sel_isEqual(ping, sel_getUid("ping")) && sel_isMapped(ping), "the functions on selectors")
    check("\(Mirror(reflecting: ping).subjectType)" == "String", "a selector is reflected as its name")
}

// ------------------------------------------------------------------------------- ObjCBool

do {
    let yes: ObjCBool = true
    check(yes.boolValue && !ObjCBool(false).boolValue && yes.description == "true" && ObjCBool(false).description == "false", "ObjCBool")
    check(RTAnswerYes() && MemoryLayout<ObjCBool>.size == 1, "a BOOL result is a Bool")
    var flag: ObjCBool = false
    RTSetFlag(&flag)
    check(flag.boolValue, "a BOOL behind a pointer is an ObjCBool")
    let sample = Sample()
    check(!sample.isPositive() && sample.responds(to: #selector(Sample.isPositive)), "a Bool result of an @objc method")
}

// ------------------------------------------------------------------- the root class in Swift

do {
    let first = NSObject(), second = NSObject()
    check(first.isEqual(first) && !first.isEqual(second) && !first.isEqual(nil) && first == first && first != second, "isEqual(_:) and == of the root class are identity")
    check(first.hash == first.hash && first.hashValue == first.hash, "hashValue is hash")
    check(Set([first, second, first]).count == 2, "objects in a Set")
    check(Keyed(1) == Keyed(1) && Keyed(1) != Keyed(2) && Set([Keyed(1), Keyed(1), Keyed(2)]).count == 2, "== and hashing go through isEqual(_:) and hash")
    check([Keyed(3): "three"][Keyed(3)] == "three", "an object as a dictionary key")

    let sample = Sample()
    _ = sample.perform(#selector(Sample.ping))
    check(sample.value == 1, "perform(_:) runs the method")
    let other = Sample()
    other.value = 41
    let echoed = sample.perform(#selector(Sample.echo(_:)), with: other)
    check(echoed?.takeUnretainedValue() === other && sample.value == 42, "perform(_:with:)")
    let third = Sample()
    third.value = 2
    check(sample.perform(#selector(Sample.join(_:_:)), with: other, with: third)?.takeUnretainedValue() === sample && sample.value == 82, "perform(_:with:with:)")

    check(sample.responds(to: #selector(Sample.ping)) && !sample.responds(to: named("pong")), "responds(to:)")
    check(sample.isKind(of: NSObject.self) && sample.isMember(of: Sample.self) && !sample.isMember(of: NSObject.self), "isKind(of:) and isMember(of:)")
    check(sample.superclass == NSObject.self && NSObject().superclass == nil && Sample.superclass() == NSObject.self && NSObject.superclass() == nil, "superclass")
    check(sample.`self`() === sample && !sample.isProxy(), "self() and isProxy()")
    check(Sample.instancesRespond(to: #selector(Sample.ping)) && !NSObject.instancesRespond(to: #selector(Sample.ping)), "instancesRespond(to:)")
    check(Sample.isSubclass(of: NSObject.self) && !NSObject.isSubclass(of: Sample.self), "isSubclass(of:)")
    check(sample.method(for: #selector(Sample.ping)) != nil && Sample.instanceMethod(for: #selector(Sample.ping)) == sample.method(for: #selector(Sample.ping)), "method(for:) and instanceMethod(for:)")
    check(sample.forwardingTarget(for: #selector(Sample.ping)) == nil && !Sample.resolveInstanceMethod(named("pong")) && !Sample.resolveClassMethod(named("pong")), "the root class forwards and resolves nothing")
    check(NSObject.hash() == NSObject.hash() && NSObject.hash() != Sample.hash(), "the hash of a class")

    let greeting = objc_getProtocol("RTGreeting")
    let tracked = RTTracked()
    check(greeting != nil && tracked.conforms(to: greeting!) && RTTracked.conforms(to: greeting!) && !sample.conforms(to: greeting!), "conforms(to:)")
    check((tracked as AnyObject) is RTGreeting && ((tracked as AnyObject) as? RTGreeting)?.greetingLength() == 5 && !((sample as AnyObject) is RTGreeting), "a cast to the protocol asks the runtime")
    check(protocol_isEqual(greeting, greeting) && text(protocol_getName(greeting!)) == "RTGreeting" && class_conformsToProtocol(RTTracked.self, greeting), "the functions on protocols")
}

// ----------------------------------------------------------------------- runtime functions

do {
    let sample = Sample()
    check(text(class_getName(Sample.self)) == "RTSample" && text(object_getClassName(sample)) == "RTSample", "the name of a class")
    check(object_getClass(sample) == Sample.self && class_getSuperclass(Sample.self) == NSObject.self && class_getSuperclass(NSObject.self) == nil, "the class of an object and its superclass")
    check(objc_getClass("RTSample") as? AnyClass == Sample.self && objc_lookUpClass("RTSample") == Sample.self && objc_lookUpClass("RTMissing") == nil, "a class by name")
    check(OBJC_OLD_DISPATCH_PROTOTYPES == 1, "Swift sees the older dispatch prototypes, with which IMP is an opaque pointer")
    check(!class_isMetaClass(Sample.self) && class_isMetaClass(object_getClass(Sample.self)) && object_isClass(Sample.self) && !object_isClass(sample), "metaclasses")
    check(class_respondsToSelector(Sample.self, #selector(Sample.ping)) && class_getInstanceMethod(Sample.self, #selector(Sample.ping)).map(method_getName) == #selector(Sample.ping), "the methods of a class")
    check(class_getInstanceSize(NSObject.self) == MemoryLayout<Int>.size && class_getInstanceSize(Sample.self) > class_getInstanceSize(NSObject.self), "the size of an instance")

    var count: UInt32 = 0
    let methods = class_copyMethodList(Sample.self, &count)
    var names = Set<String>()
    for index in 0 ..< Int(count) { names.insert(text(sel_getName(method_getName(methods![index])))) }
    free(methods)
    check(names.isSuperset(of: ["ping", "echo:", "join::", "isPositive", "name"]), "the method list of a Swift class holds its @objc methods")

    // A class made at run time, with a method that is a C function.
    let made: AnyClass? = objc_allocateClassPair(NSObject.self, "RTMade", 0)
    let answer: @convention(c) (AnyObject, Selector) -> AnyObject = { receiver, _ in receiver }
    let added = made != nil && class_addMethod(made, named("answer"), unsafeBitCast(answer, to: IMP.self), "@@:")
    if let made { objc_registerClassPair(made) }
    let instance = (made as? NSObject.Type)?.init()
    check(added && instance != nil && instance!.responds(to: named("answer")) && instance!.perform(named("answer"))?.takeUnretainedValue() === instance,
          "a class made with objc_allocateClassPair answers the method added to it")
    check(objc_lookUpClass("RTMade") == made && text(class_getName(made)) == "RTMade" && objc_allocateClassPair(NSObject.self, "RTMade", 0) == nil, "and is registered under its name once")

    // Implementations exchanged and set.
    let first = Sample(), second = Sample()
    let swapped: @convention(c) (AnyObject, Selector) -> AnyObject = { _, _ in RTTracked() }
    let method = class_getInstanceMethod(Sample.self, #selector(Sample.name))!
    let original = method_setImplementation(method, unsafeBitCast(swapped, to: IMP.self))
    check(first.perform(#selector(Sample.name))?.takeUnretainedValue() is RTTracked, "method_setImplementation replaces what a message runs")
    check(method_setImplementation(method, original) == unsafeBitCast(swapped, to: IMP.self) && second.perform(#selector(Sample.name))?.takeUnretainedValue() === second,
          "and answers the implementation it replaced")
    check(method_getNumberOfArguments(method) == 2 && text(method_getTypeEncoding(method)).hasPrefix("@"), "the arguments and the type encoding of a method")
}

// --------------------------------------------------------------------- associated objects

do {
    let before = RTTracked.live()
    var key = 0
    let owner = NSObject()
    withUnsafePointer(to: &key) { key in
        objc_setAssociatedObject(owner, key, RTTracked(), .OBJC_ASSOCIATION_RETAIN_NONATOMIC)
        check(RTTracked.live() == before + 1 && objc_getAssociatedObject(owner, key) is RTTracked, "a retained associated object lives with its owner")
        objc_setAssociatedObject(owner, key, nil, .OBJC_ASSOCIATION_RETAIN_NONATOMIC)
        check(RTTracked.live() == before && objc_getAssociatedObject(owner, key) == nil, "and is released when the association is set to nil")
        objc_setAssociatedObject(owner, key, RTTracked(), .OBJC_ASSOCIATION_RETAIN)
        objc_removeAssociatedObjects(owner)
        check(RTTracked.live() == before, "objc_removeAssociatedObjects releases them")
        do {
            let held = RTTracked()
            objc_setAssociatedObject(owner, key, held, .OBJC_ASSOCIATION_ASSIGN)
            check(RTTracked.live() == before + 1 && objc_getAssociatedObject(owner, key) as? RTTracked === held, "an assigned associated object is found while it lives")
        }
        check(RTTracked.live() == before, "and the association does not keep it alive")
        objc_setAssociatedObject(owner, key, nil, .OBJC_ASSOCIATION_ASSIGN)
    }
    check(objc_AssociationPolicy.OBJC_ASSOCIATION_ASSIGN.rawValue == 0 && objc_AssociationPolicy.OBJC_ASSOCIATION_RETAIN_NONATOMIC.rawValue == 1
          && objc_AssociationPolicy.OBJC_ASSOCIATION_COPY_NONATOMIC.rawValue == 3 && objc_AssociationPolicy.OBJC_ASSOCIATION_RETAIN.rawValue == 0o1401
          && objc_AssociationPolicy.OBJC_ASSOCIATION_COPY.rawValue == 0o1403 && objc_AssociationPolicy(rawValue: 1) == .OBJC_ASSOCIATION_RETAIN_NONATOMIC, "the association policies")
}

// ----------------------------------------------------------------------- autorelease pools

struct Stop: Error {}

do {
    let before = RTTracked.live()
    let length: Int = autoreleasepool {
        let made = RTMakeAutoreleased() as! RTTracked
        check(RTTracked.live() == before + 1, "an autoreleased object lives inside the pool")
        return made.greetingLength()
    }
    check(length == 5 && RTTracked.live() == before, "autoreleasepool(invoking:) answers what its body answers and drains the pool")
    do {
        try autoreleasepool { () throws -> Void in
            RTAutoreleaseTracked()
            throw Stop()
        }
        check(false, "an error thrown by the body is thrown on")
    } catch {
        check(error is Stop && RTTracked.live() == before, "an error thrown by the body is thrown on, and the pool is drained")
    }
    autoreleasepool {
        RTAutoreleaseTracked()
        autoreleasepool {
            RTAutoreleaseTracked()
            check(RTTracked.live() == before + 2, "an object autoreleased inside a pool lives until the pool is drained")
        }
        check(RTTracked.live() == before + 1, "an inner pool is drained alone")
    }
    check(RTTracked.live() == before, "the outer pool afterwards")
}

// ----------------------------------------------------------------------------- the rest

do {
    let lock = NSObject()
    check(objc_sync_enter(lock) == Int32(OBJC_SYNC_SUCCESS) && objc_sync_exit(lock) == Int32(OBJC_SYNC_SUCCESS), "objc_sync_enter and objc_sync_exit")
    check(objc_sync_exit(lock) == Int32(OBJC_SYNC_NOT_OWNING_THREAD_ERROR), "objc_sync_exit without the lock")
    weak var weakly: RTTracked?
    do {
        let strong = RTTracked()
        weakly = strong
        check(weakly === strong, "a weak reference to an Objective-C object")
    }
    check(weakly == nil, "is nil when the object is gone")
    check(text(RTPlainRootClassName()) == "NSObject", "the headers read as C")
    // What a client declares with OBJC_ENUM, OBJC_OPTIONS, OBJC_EXTERN and OBJC_EXPORT (Helpers.h).
    let light: RTShade? = RTShade(rawValue: 4)
    check(light == .light && RTShade.dark.rawValue == -1 && MemoryLayout<RTShade>.size == MemoryLayout<Int>.size, "an OBJC_ENUM is an enumeration of its integer type")
    let both: RTSides = [.left, .right]
    check(both.rawValue == 3 && both.contains(.right) && !RTSides.left.contains(.right) && RTSides(rawValue: 2) == .right, "an OBJC_OPTIONS is a set of options")
    check(RTPlainSides(.light) == both && RTPlainSides(.dark) == .left && RTPlainValue == 7, "a function and a variable declared with OBJC_EXPORT and OBJC_EXTERN")
}

RTPlainChecks()
RTManualChecks()
RTAutomaticChecks()
check(RTManualInitialized() == 1, "+initialize ran once")
print("checks:", RTChecks())
