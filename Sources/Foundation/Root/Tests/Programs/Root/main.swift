// SPDX-License-Identifier: Apache-2.0
// The Swift half of the program Root: what Foundation adds to the root class, used from
// Swift. Without an argument it prints one line for every check that fails and, last, the
// number of checks made, which the test states. With an argument it reaches the member the
// argument names (FRReach) and must not come back.

import Foundation

func check(_ holds: Bool, _ what: String, line: Int32 = #line) {
    FRCheck(holds ? 1 : 0, what, "main.swift", line)
}

/// A class whose root is Swift's own and not NSObject.
final class Native {}

private final class PrivatePage: NSObject {
    override var debugDescription: String { "private page" }
}

if CommandLine.arguments.count > 1 {
    if CommandLine.arguments[1] == "unrecognized-swift" {
        _ = FRSendSum(Native())
    }
    FRReach(CommandLine.arguments[1])
}

final class Page: NSObject, NSCopying, NSMutableCopying {
    var text = "page"
    var copies = 0

    func copy(with zone: NSZone? = nil) -> Any {
        let made = Page()
        made.text = text
        made.copies = copies + 1
        return made
    }

    func mutableCopy(with zone: NSZone? = nil) -> Any {
        let made = Page()
        made.text = text + " (mutable)"
        return made
    }
}

final class Relay: NSObject {
    var target: AnyObject?
    var asked: [Selector] = []

    override func forwardingTarget(for aSelector: Selector!) -> Any? {
        asked.append(aSelector)
        return target
    }
}

// What `import Foundation` alone gives a Swift source.
do {
    let object = NSObject()
    let selector = #selector(NSObject.isEqual(_:))
    check(object.responds(to: selector) && "\(selector)" == "isEqual:", "the root class and Selector")
    let flag: ObjCBool = true
    check(flag.boolValue && autoreleasepool { 3 } == 3, "ObjCBool and autoreleasepool(invoking:)")
    check(String(cString: class_getName(NSObject.self)) == "NSObject", "the functions of the runtime")
}

// Printing: the description of an instance is the name of its class and its address, for
// Objective-C's message and for every way Swift prints a value.
do {
    let object = NSObject()
    let address = String(UInt(bitPattern: Unmanaged.passUnretained(object).toOpaque()), radix: 16)
    check(object.description == "<NSObject: 0x\(address)>" && object.debugDescription == object.description, "description and debugDescription of the root class")
    check("\(object)" == object.description && String(describing: object) == object.description && String(reflecting: object) == object.description
        && (object as any CustomStringConvertible).description == object.description, "interpolation, String(describing:), String(reflecting:) and the protocol")
    check(Page().description.hasPrefix("<Root.Page: 0x") && FRNote().description.hasPrefix("<FRNote: 0x"), "a class written in Swift is named with its module")
    check(("text" as NSString).description == "text" && String(describing: "text" as NSString) == "text", "a string describes itself as its contents")

    final class Debugged: NSObject {
        override var debugDescription: String { "debug" }
    }
    let custom = Debugged()
    let hex = String(UInt(bitPattern: Unmanaged.passUnretained(custom).toOpaque()), radix: 16)
    let expected = "<\(NSStringFromClass(Debugged.self)): 0x\(hex)>"
    check(String(describing: custom) == expected && "\(custom)" == expected, "a debug override leaves the default description intact")
    check(String(reflecting: custom) == "debug", "reflection uses the debug override")

    // A private class's runtime name includes a discriminator from this build.
    let page = PrivatePage()
    let name = String(cString: class_getName(PrivatePage.self))
    let pageAddress = String(UInt(bitPattern: Unmanaged.passUnretained(page).toOpaque()), radix: 16)
    let pageDescription = "<\(name): 0x\(pageAddress)>"
    check(NSStringFromClass(PrivatePage.self) == name && page.description == pageDescription,
          "a private class keeps its full runtime name in the default description")
    check(String(describing: page) == pageDescription && "\(page)" == pageDescription,
          "describing and interpolating a private instance preserve its runtime name and address")
    check(page.debugDescription == "private page" && String(reflecting: page) == "private page",
          "reflection uses the private class's debug override")

    final class Described: NSObject {
        override class func description() -> String { "class" }
        override var description: String { "instance" }
    }
    let erased: NSObject = Described()
    check(Described.debugDescription() == "class" && erased.debugDescription == "instance", "both debug defaults follow description overrides")
    check(String(describing: erased) == "instance" && String(reflecting: erased) == "instance", "printing an upcast object uses its override")
}

// Copying.
do {
    let page = Page()
    let copy = page.copy() as? Page
    check(copy != nil && copy !== page && copy?.text == "page" && copy?.copies == 1, "copy() calls copy(with:) of a Swift class")
    check((page.mutableCopy() as? Page)?.text == "page (mutable)", "mutableCopy() calls mutableCopy(with:)")
    check((page.copy(with: nil) as? Page)?.copies == 1 && (page.copy() as AnyObject) is NSCopying, "copy(with:) takes a zone that is nil")
    let note = FRNote()
    note.number = 7
    check((note.copy() as? FRNote)?.number == 7 && (note.mutableCopy() as? FRNote)?.mutableKind == true, "the copies of an Objective-C class")
    check((note as AnyObject) is NSCopying && (note as AnyObject) is NSMutableCopying && !((NSObject() as AnyObject) is NSCopying), "casts to the copying protocols ask the runtime")
    let erased: NSCopying = page
    check((erased.copy(with: nil) as? Page)?.copies == 1, "a value of the protocol's type")
}

// Forwarding.
do {
    let relay = Relay()
    relay.target = FRCalculator()
    check(FRSendSum(relay) == 285 && relay.asked.count == 1 && "\(relay.asked[0])" == "sum:::::::::", "forwardingTarget(for:) of a Swift class is asked for the selector")
    check(FRSendMix(relay) == 306.5, "floating-point arguments reach the target")
    let box = FRSendBox(relay)
    check(box.x == 1.25 && box.height == 5 && box.tag == 77 && relay.asked.count == 3, "a structure comes back from the target")
    check(!relay.responds(to: relay.asked[0]), "the receiver still has no method for the selector")
}

// Setter selection and conversion of the boxed value (NumberFormatter.md).
final class Fields: NSObject {
    @objc dynamic var enabled = false
    @objc dynamic var signedByte: Int8 = 0
    @objc dynamic var byte: UInt8 = 0
    @objc dynamic var short: Int16 = 0
    @objc dynamic var unsignedShort: UInt16 = 0
    @objc dynamic var count: Int32 = 0
    @objc dynamic var capacity: UInt32 = 0
    @objc dynamic var size: UInt64 = 0
    @objc dynamic var fraction: Float = 0
    @objc dynamic var ratio: Double = 0
    @objc dynamic var owner: NSObject?
    var total: Int64 = 0

    @objc(_setTotal:) func update(_ value: Int64) { total = value }
    @objc(_setCount:) func alternate(_ value: Int32) { count = -value }
}

do {
    let fields = Fields()
    let set: (Any?, String) -> Void = (fields as NSObject).setValue(_:forKey:)
    set(true, "enabled")
    check(fields.enabled, "Bool setter")
    set(-2, "signedByte")
    set(257, "byte")
    check(fields.signedByte == -2 && fields.byte == 1, "signed and truncating unsigned byte setters")
    set(-1024, "short")
    set(UInt16.max, "unsignedShort")
    check(fields.short == -1024 && fields.unsignedShort == .max, "short setters")
    set(128, "count")
    check(fields.count == 128, "setCount: precedes _setCount:")
    set(UInt32.max, "capacity")
    check(fields.capacity == .max, "unsigned int setter")
    set(Int64.min, "total")
    check(fields.total == .min, "_setTotal: used when setTotal: is absent")
    set(UInt64.max, "size")
    check(fields.size == .max, "full unsigned range")
    set(Double.infinity, "fraction")
    set(Double.nan, "ratio")
    check(fields.fraction == .infinity && fields.ratio.isNaN, "nonfinite floating-point setters")
    set(-1.5, "fraction")
    set(NSNumber(value: 2.75), "ratio")
    check(fields.fraction == -1.5 && fields.ratio == 2.75, "Float and Double setters")
    let page = Page()
    set(page, "owner")
    check(fields.owner === page, "object setter retains identity")
    set(nil, "owner")
    check(fields.owner == nil, "object setter takes nil")
    let note = FRNote()
    note.setValue(-7, forKey: "number")
    check(note.number == -7, "Objective-C setter")
}

FRObjectiveCChecks()
print("checks:", FRChecks())
