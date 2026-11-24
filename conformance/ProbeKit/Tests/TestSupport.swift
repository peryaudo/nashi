// SPDX-License-Identifier: Apache-2.0

import Foundation
import XCTest
@testable import ProbeKit

/// A log shared with the closures of a test.
final class Log: @unchecked Sendable {
    private let lock = NSLock()
    private var items: [String] = []

    func add(_ item: String) {
        lock.lock()
        items.append(item)
        lock.unlock()
    }

    var all: [String] {
        lock.lock()
        defer { lock.unlock() }
        return items
    }
}

/// A number that `JSONSerialization` read, whichever type the platform gives it.
func jsonNumber(_ value: Any?) -> Double? {
    if let number = value as? NSNumber { return number.doubleValue }
    if let number = value as? Double { return number }
    if let number = value as? Int { return Double(number) }
    return nil
}

/// Checks that `body` throws an error whose text contains `expected`.
func assertFails(_ expected: String, file: StaticString = #filePath, line: UInt = #line, _ body: () throws -> Void) {
    do {
        try body()
        XCTFail("nothing was thrown; expected: \(expected)", file: file, line: line)
    } catch {
        XCTAssertTrue("\(error)".contains(expected), "the error was: \(error)", file: file, line: line)
    }
}

/// Runs the calling test again in a child process in which `body` executes, and checks that the
/// child is killed by a signal after printing `message`. This is how the public entry points,
/// which stop the probe instead of throwing, are tested on their real path.
func assertStops(
    _ message: String, in testCase: XCTestCase, test: String = #function,
    file: StaticString = #filePath, line: UInt = #line, _ body: () -> Void
) throws {
    let name = String(test.prefix { $0 != "(" })
    let variable = "PROBEKIT_TEST_TRAP_CHILD"
    if ProcessInfo.processInfo.environment[variable] == name {
        body()
        return
    }
    let child = Process()
    child.executableURL = URL(fileURLWithPath: CommandLine.arguments[0])
    child.arguments = ["\(String(reflecting: type(of: testCase)))/\(name)"]
    var environment = ProcessInfo.processInfo.environment
    environment[variable] = name
    environment["SWIFT_BACKTRACE"] = "enable=no"
    child.environment = environment
    let pipe = Pipe()
    child.standardError = pipe
    child.standardOutput = FileHandle.nullDevice
    try child.run()
    let output = String(decoding: pipe.fileHandleForReading.readDataToEndOfFile(), as: UTF8.self)
    child.waitUntilExit()
    XCTAssertEqual(child.terminationReason, .uncaughtSignal, "the child was not stopped; stderr: \(output)", file: file, line: line)
    XCTAssertTrue(output.contains("ProbeKit: "), "stderr was: \(output)", file: file, line: line)
    XCTAssertTrue(output.contains(message), "stderr was: \(output)", file: file, line: line)
}
