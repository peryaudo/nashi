// SPDX-License-Identifier: Apache-2.0
// The description of an instance of the root class: the name of its class and its address
// between angle brackets, as `description` of NSObject in swiftlang/swift-corelibs-foundation
// (Sources/Foundation/NSObject.swift) makes it; `debugDescription` answers the same there.
//
// The name of a class is its Objective-C runtime name, except that the Swift 1 mangling of a
// top-level class, `_TtC<module><class>` with both length-prefixed (`s` for the module Swift),
// reads `Module.Class`, as `copySwiftV1DemangledName` in apple-oss-distributions/objc4
// (runtime/objc-runtime-new.mm) turns it. Every other mangled name stays as it is: a nested,
// local, private or generic class (docs/spec/Foundation/URLComponents.md, A30).

import ObjectiveC

@_cdecl("_NashiFoundationDescribe")
internal func describe(_ object: AnyObject) -> NSString {
    let address = String(UInt(bitPattern: Unmanaged.passUnretained(object).toOpaque()), radix: 16)
    return "<\(NSStringFromClass(Swift.type(of: object))): 0x\(address)>"._bridgeToObjectiveC()
}

public func NSStringFromClass(_ aClass: AnyClass) -> String {
    let runtimeName = String(cString: class_getName(aClass))
    return topLevelSwiftClassName(runtimeName) ?? runtimeName
}

/// `Module.Class` of the Swift 1 mangled name of a top-level class, `nil` for any other name.
private func topLevelSwiftClassName(_ mangled: String) -> String? {
    var rest = Substring(mangled)
    guard rest.hasPrefix("_TtC") else { return nil }
    rest = rest.dropFirst(4)
    let module: Substring
    if rest.hasPrefix("Ss") {
        module = "Swift"
        rest = rest.dropFirst(2)
    } else if rest.hasPrefix("s") {
        module = "Swift"
        rest = rest.dropFirst(1)
    } else {
        guard let name = lengthPrefixed(&rest) else { return nil }
        module = name
    }
    guard let name = lengthPrefixed(&rest), rest.isEmpty else { return nil }
    return "\(module).\(name)"
}

/// The identifier a decimal length without a leading zero announces, taken from the front.
private func lengthPrefixed(_ text: inout Substring) -> Substring? {
    let digits = text.utf8.prefix(while: { $0 >= UInt8(ascii: "0") && $0 <= UInt8(ascii: "9") })
    guard let first = digits.first, first != UInt8(ascii: "0"), digits.count <= 9 else { return nil }
    let length = digits.reduce(0) { $0 * 10 + Int($1 - UInt8(ascii: "0")) }
    let body = text.utf8.dropFirst(digits.count)
    guard body.count >= length else { return nil }
    let end = body.index(body.startIndex, offsetBy: length)
    text = Substring(body[end...])
    return Substring(body[..<end])
}
