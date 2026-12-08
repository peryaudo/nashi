// SPDX-License-Identifier: Apache-2.0
// The program URLComponents: what the probes of Foundation/URLComponents do not observe of the
// two classes (docs/spec/Foundation/URLComponents.md, T1, N6 to N8). It prints one line for
// every check that fails and, last, the number of checks made, which the test states. With the
// argument `nil-item` it converts a nil NSURLQueryItem, which ends the process; with
// `subclass-copy` it copies an object of its own subclass and prints what the copy is; with
// `subclass-convert`, `tagged-convert`, `subclass-force` or `subclass-conditional` it converts
// such an object to URLComponents, and with `null-init`, `url-init` or `data-init` it makes an
// NSNull, NSURL or NSData, which are not implemented.

import Foundation

nonisolated(unsafe) var checks = 0

func check(_ holds: Bool, _ what: String, line: Int = #line) {
    checks += 1
    if !holds {
        print("main.swift:\(line): \(what)")
    }
}

/// A value the optimizer cannot see through.
@inline(never)
func opaque<T>(_ value: T) -> T {
    value
}

final class OwnComponents: NSURLComponents {}

final class TaggedComponents: NSURLComponents {
    let tag: Int

    init(tag: Int) {
        self.tag = tag
        super.init()
    }
}

final class OwnItem: NSURLQueryItem {}

final class TaggedItem: NSURLQueryItem {
    let tag: Int

    init(tag: Int) {
        self.tag = tag
        super.init(name: "t", value: nil)
    }

    required init?(coder: NSCoder) {
        return nil
    }
}

if CommandLine.arguments.count == 2 && CommandLine.arguments[1] == "nil-item" {
    _ = URLQueryItem._unconditionallyBridgeFromObjectiveC(opaque(nil))
    print("returned")
    exit(0)
}

if CommandLine.arguments.count == 2 && CommandLine.arguments[1] == "subclass-copy" {
    let receiver = OwnComponents()
    let value: Any = receiver.copy(with: nil)
    let copied = receiver.copy(with: nil) as AnyObject
    print("returned")
    print(unsafeBitCast(copied, to: UInt.self) == 0 ? "null" : "an object")
    print([copied is NSObject, copied is NSURLComponents, copied is NSCopying, copied is NSNull, copied === receiver])
    print([value is AnyObject?, value is Int, value is String, value is URLComponents, value is NSURLComponents])
    exit(0)
}

for (argument, make) in [("null-init", { _ = NSNull() }), ("url-init", { _ = NSURL() }), ("data-init", { _ = NSData() })] as [(String, () -> Void)]
    where CommandLine.arguments.count == 2 && CommandLine.arguments[1] == argument {
    make()
    print("returned")
    exit(0)
}

if CommandLine.arguments.count == 2 && CommandLine.arguments[1] == "subclass-convert" {
    _ = (OwnComponents() as NSURLComponents) as URLComponents
    print("returned")
    exit(0)
}

if CommandLine.arguments.count == 2 && CommandLine.arguments[1] == "tagged-convert" {
    _ = (TaggedComponents(tag: opaque(7)) as NSURLComponents) as URLComponents
    print("returned")
    exit(0)
}

if CommandLine.arguments.count == 2 && CommandLine.arguments[1] == "subclass-force" {
    var forced: URLComponents?
    URLComponents._forceBridgeFromObjectiveC(OwnComponents(), result: &forced)
    print("returned")
    exit(0)
}

if CommandLine.arguments.count == 2 && CommandLine.arguments[1] == "subclass-conditional" {
    var conditional: URLComponents?
    _ = URLComponents._conditionallyBridgeFromObjectiveC(OwnComponents(), result: &conditional)
    print("returned")
    exit(0)
}

// A value through its object and back is the same value, with its encoded components.
var value = URLComponents(string: "https://u:p%3Aq@example.com:8443/a/b%20c?x=1&y#frag%2Fx")!
value.port = 99999
let object = value as NSURLComponents
check(type(of: object) != NSURLComponents.self, "a converted value is an object of the subclass")
check(NSStringFromClass(type(of: object)) == "_NSSwiftURLComponents", "the subclass's Objective-C name")
check((object as URLComponents) == value, "a value through its object and back")
check((object as URLComponents).percentEncodedFragment == "frag%2Fx", "the encoded fragment is kept")
check((object as URLComponents).port == 99999, "the port is kept")
let copied = object.copy(with: nil) as! NSURLComponents
check(copied !== object && (copied as URLComponents) == value, "a copy holds the same value")
check((NSURLComponents() as URLComponents) == URLComponents(), "a new object is the empty value")
check(URLComponents._unconditionallyBridgeFromObjectiveC(opaque(nil)) == URLComponents(), "nil is the empty value")
var conditional: URLComponents?
check(URLComponents._conditionallyBridgeFromObjectiveC(object, result: &conditional) && conditional == value, "the conditional conversion")
var forced: URLComponents?
URLComponents._forceBridgeFromObjectiveC(object, result: &forced)
check(forced == value, "the forced conversion")

// A program's own subclass gets an object of its class; its conversion is not implemented.
let own = OwnComponents()
check(type(of: own) == OwnComponents.self, "init() of a subclass makes an object of that subclass")
check(type(of: NSURLComponents()) == type(of: object), "init() and a conversion make objects of one class")
check(NSStringFromClass(OwnComponents.self) == "URLComponents.OwnComponents", "a Swift class is named with its module")
let tagged = TaggedComponents(tag: opaque(7))
check(type(of: tagged) == TaggedComponents.self && tagged.tag == 7, "a designated initializer of a subclass keeps its object")

// Items: by name and value, a nil value and the empty one apart.
let item = URLQueryItem(name: "a b&", value: "%41+é")
let itemObject = item as NSURLQueryItem
check(NSStringFromClass(type(of: itemObject)) == "_NSSwiftURLQueryItem", "a converted item is an object of the subclass")
check(type(of: NSURLQueryItem(name: "n", value: nil)) == type(of: itemObject), "init(name:value:) and a conversion make objects of one class")
let itemCopy = itemObject.copy(with: nil) as! NSURLQueryItem
check(itemCopy !== itemObject && type(of: itemCopy) == type(of: itemObject) && (itemCopy as URLQueryItem) == item, "an item's copy")
check(itemObject.name == "a b&" && itemObject.value == "%41+é", "the object's name and value")
check((itemObject as URLQueryItem) == item, "an item through its object and back")
check(((URLQueryItem(name: "k", value: nil) as NSURLQueryItem) as URLQueryItem).value == nil, "a nil value stays nil")
check(((URLQueryItem(name: "k", value: "") as NSURLQueryItem) as URLQueryItem).value == "", "an empty value stays empty")
check(URLQueryItem._unconditionallyBridgeFromObjectiveC(NSURLQueryItem(name: "n", value: "v")) == URLQueryItem(name: "n", value: "v"),
      "the unconditional conversion of an object")
let ownItem = OwnItem(name: "o", value: "p")
check(type(of: ownItem) == OwnItem.self && ownItem.name == "o" && ownItem.value == "p", "init(name:value:) of a subclass makes an object of that subclass")
let taggedItem = TaggedItem(tag: opaque(5))
check(type(of: taggedItem) == TaggedItem.self && taggedItem.tag == 5 && taggedItem.name == "t" && taggedItem.value == nil,
      "a designated initializer of an item's subclass keeps its object")
check((ownItem.copy(with: nil) as AnyObject) === ownItem, "the copy of an object of an item's subclass is the receiver")
check((taggedItem.copy(with: nil) as AnyObject) === taggedItem, "so is that of a subclass with an initializer of its own")
let items: [URLQueryItem] = [URLQueryItem(name: "n", value: "v"), URLQueryItem(name: "m", value: nil)]
let objects = items.map { $0 as NSURLQueryItem }
check(objects.map { $0 as URLQueryItem } == items, "items through their objects in order")

print("checks: \(checks)")
