// SPDX-License-Identifier: Apache-2.0
// The program URLComponents: what the probes of Foundation/URLComponents do not observe of the
// two classes (docs/spec/Foundation/URLComponents.md, T1, N6 to N8, N14). It prints one line for
// every check that fails and, last, the number of checks made, which the test states. With the
// argument `nil-item` it converts a nil NSURLQueryItem, which ends the process; with
// `subclass-copy` it prints what the copy of an object of its own subclass is; with
// `subclass-convert`, `tagged-convert`, `subclass-force` or `subclass-conditional` it converts
// such an object to URLComponents. The latter conversions reach unimplemented members.
// With `url-init` it checks NSURL() and its bridge (docs/spec/Foundation/NSURL.md C8 and B9).
// With `item-description` it checks the unmasked address as well as both fields.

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
    var value: Any = receiver.copy(with: nil)
    let copied = receiver.copy(with: nil) as AnyObject
    print("returned")
    print([withUnsafeBytes(of: &value) { $0.load(as: UInt.self) == 0 }, unsafeBitCast(value as AnyObject, to: UInt.self) == 0, value is NSURLComponents, unsafeBitCast(copied, to: UInt.self) == 0])
    print([copied is NSObject, copied is NSURLComponents, copied is NSCopying, copied is NSNull, copied === receiver])
    withExtendedLifetime((receiver, value, copied)) {}
    exit(0)
}

if CommandLine.arguments.count == 2 && CommandLine.arguments[1] == "url-init" {
    let object = NSURL()
    check(object.relativeString == "", "NSURL() relativeString")
    check(object.absoluteString == "", "NSURL() absoluteString")
    check(object.path == nil, "NSURL() path")
    let empty = NSURL(string: "")
    check(empty.map { object.isEqual($0) } == true, "NSURL() equals the empty URL")
    let value = object as URL
    check(value.relativeString == "", "bridged relativeString")
    check(value.absoluteString == "", "bridged absoluteString")
    print("checks: \(checks)")
    exit(0)
}

// U31. Invalid component assignments end the process after conversion.
if CommandLine.arguments.count == 2 {
    switch CommandLine.arguments[1] {
    case "invalid-scheme": NSURLComponents(string: "http://h/")!.scheme = "1a"
    case "invalid-user": NSURLComponents(string: "http://h/")!.percentEncodedUser = "a b"
    case "invalid-host": NSURLComponents(string: "http://h/")!.percentEncodedHost = "["
    case "negative-port": NSURLComponents().port = NSNumber(value: -1)
    case "negative-infinity-port": NSURLComponents().port = NSNumber(value: -Double.infinity)
    case "unsigned-overflow-port": NSURLComponents().port = NSNumber(value: UInt64.max)
    default: break
    }
}

if CommandLine.arguments.count == 2 && CommandLine.arguments[1] == "item-description" {
    func verify(_ item: NSURLQueryItem, _ fields: String) {
        let address = Unmanaged.passUnretained(item).toOpaque()
        let hex = String(UInt(bitPattern: address), radix: 16)
        check(item.description == "<_NSSwiftURLQueryItem 0x\(hex)> {\(fields)}", fields)
    }
    verify(NSURLQueryItem(name: "x", value: "y"), "name = x, value = y")
    verify(NSURLQueryItem(name: "", value: nil), "name = , value = (null)")
    verify(URLQueryItem(name: "é", value: "") as NSURLQueryItem, "name = é, value = ")
    let bridged = URLQueryItem(name: "a b", value: "%2B&") as NSURLQueryItem
    verify(bridged, "name = a b, value = %2B&")
    verify(bridged.copy(with: nil) as! NSURLQueryItem, "name = a b, value = %2B&")
    print("checks: \(checks)")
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
check(object.isEqual(value as NSURLComponents), "independent bridges compare equal")
check(object.isEqual(copied), "components compare equal to their copy")
check(!object.isEqual(NSURLComponents()), "different components compare unequal")
check(!object.isEqual(nil), "components are unequal to nil")
check(object.hash == value.hashValue && copied.hash == value.hashValue, "components hash their value")
check(object.description == value.description, "components describe their value")
check((NSURLComponents() as URLComponents) == URLComponents(), "a new object is the empty value")
check(URLComponents._unconditionallyBridgeFromObjectiveC(opaque(nil)) == URLComponents(), "nil is the empty value")
var conditional: URLComponents?
check(URLComponents._conditionallyBridgeFromObjectiveC(object, result: &conditional) && conditional == value, "the conditional conversion")
var forced: URLComponents?
URLComponents._forceBridgeFromObjectiveC(object, result: &forced)
check(forced == value, "the forced conversion")

// The mutable object, a prior bridge and a copy have independent component values.
object.percentEncodedPath = "/some%20text"
check(object.path == "/some text", "the encoded setter updates the decoded path")
check((object as URLComponents).percentEncodedPath == "/some%20text", "a new bridge sees mutations")
check((copied as URLComponents) == value && forced == value, "the copy and earlier bridge keep their values")
copied.percentEncodedPath = nil
check(copied.path == "" && object.path == "/some text", "clearing the copy's path leaves the original alone")
object.percentEncodedQueryItems = [URLQueryItem(name: "a%26b", value: "%3D")]
check(object.queryItems == [URLQueryItem(name: "a&b", value: "=")], "encoded query items decode")
object.path = "relative"
let missing = object.rangeOfPath
check(object.string == nil && missing.location == NSNotFound && missing.length == 0, "no range without a string")

let base = URL(string: "https://host/a/")!
let relative = URL(string: "b", relativeTo: base)!
let unresolved = NSURLComponents(url: relative, resolvingAgainstBaseURL: false)!
check(unresolved.string == "b", "keep a relative reference")
check(unresolved.url(relativeTo: base)?.absoluteString == "https://host/a/b", "resolve against a supplied base")
check(NSURLComponents(url: relative, resolvingAgainstBaseURL: true)?.string == "https://host/a/b", "resolve at construction")
check(NSURLComponents(string: "a b", encodingInvalidCharacters: false) == nil, "strict parsing rejects a space")
check(NSURLComponents(string: "a b", encodingInvalidCharacters: true)?.percentEncodedPath == "a%20b", "repair a space")

let ports = NSURLComponents()
let assigned = NSNumber(value: 8443)
ports.port = assigned
ports.host = "host"
check(ports.port === assigned && ports.port === ports.port, "an integer port retains its identity across other edits")
let saved = ports.copy(with: nil) as! NSURLComponents
ports.port = NSNumber(value: 42.75)
check(ports.port?.intValue == 42, "fractional port truncates")
check(ports.port?.doubleValue == 42 && (ports as URLComponents).port == 42, "object and bridge expose the integer")
check(saved.port?.intValue == 8443 && (saved as URLComponents).port == 8443, "a copy keeps its port")
ports.port = nil
check(ports.port == nil && (ports as URLComponents).port == nil, "clearing the port also clears its box")
ports.port = NSNumber(value: Double.nan)
check(ports.port?.intValue == 0, "NaN port uses NSNumber's zero")
ports.port = NSNumber(value: Double.infinity)
check(ports.port?.intValue == Int.max, "infinite port saturates")
ports.port = NSNumber(value: Double.greatestFiniteMagnitude)
check(ports.port?.intValue == Int.max, "large finite port saturates")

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
let direct = NSURLQueryItem(name: item.name, value: item.value)
check(direct.isEqual(NSURLQueryItem(name: item.name, value: item.value)), "independent query items compare equal")
check(itemObject.isEqual(itemCopy), "a query item compares equal to its copy")
check(itemObject.isEqual(OwnItem(name: item.name, value: item.value)), "a concrete item compares by the subclass's fields")
check(!NSURLQueryItem(name: "k", value: nil).isEqual(NSURLQueryItem(name: "k", value: "")), "nil and empty values differ")
check(!itemObject.isEqual(nil), "a query item is unequal to nil")
check(!itemObject.isEqual(object) && !object.isEqual(itemObject), "different reference types compare unequal")
check(direct.hash == item.hashValue && itemCopy.hash == item.hashValue, "query items hash their value")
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
