// SPDX-License-Identifier: Apache-2.0
// The program Alone: a client of the module ObjectiveC that does not import Foundation, so
// that Foundation's library is not loaded. Without an argument it prints one line for every
// check that fails and, last, the number of checks made, which the test states. With an
// argument it reaches the member the argument names and must not come back.

import ObjectiveC

var checks = 0

func check(_ holds: Bool, _ what: String, line: Int = #line) {
    checks += 1
    if !holds {
        print("FAILED (main.swift:\(line)): \(what)")
    }
}

final class Relay: NSObject {
    var target: AnyObject?
    var asked = 0

    override func forwardingTarget(for aSelector: Selector!) -> Any? {
        asked += 1
        return target
    }
}

if CommandLine.arguments.count > 1 {
    let object = NSObject()
    switch CommandLine.arguments[1] {
    case "swift-print": print(object)
    case "swift-interpolation": print("\(object)")
    case "swift-describing": print(String(describing: object))
    case "swift-reflecting": print(String(reflecting: object))
    case "swift-description": print(object.description)
    case "swift-debugDescription": print(object.debugDescription)
    case "swift-existential": print((object as any CustomStringConvertible).description)
    default: OAReach(CommandLine.arguments[1])
    }
    print("returned from", CommandLine.arguments[1])
} else {
    let proxy = OAProxy()
    proxy.target = OAAnswerer()
    check(OASendAnswer(proxy) == 42 && proxy.asked == 1, "forwardingTargetForSelector: of an Objective-C class is asked")
    let relay = Relay()
    relay.target = OAAnswerer()
    check(OASendAnswer(relay) == 42 && relay.asked == 1, "forwardingTarget(for:) of a Swift class is asked")
    check(!proxy.responds(to: #selector(OAAnswerer.answer)) && !relay.responds(to: #selector(OAAnswerer.answer)), "neither has the method itself")
    print("checks:", checks)
}
