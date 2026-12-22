// SPDX-License-Identifier: Apache-2.0

// Tests of NotificationCenter, Notification and NSNotification on the Nashi target
// (Sources/Foundation/Notification) beside the probes of Foundation/NotificationCenter, which
// judge everything a probe observes: what the memo lists as not probed, what needs a second
// thread, and a process that ends. They lie in this target because it is the one of Foundation
// that the package holds; they share its one build of the modules (FrameworkBuild.swift).

import Foundation
import XCTest

private let notificationPrograms = repository.appendingPathComponent("Sources/Foundation/Notification/Tests/Programs")

final class NotificationTests: XCTestCase {
    /// Senders that are converted values, the equality and the hash of the two types, the
    /// conversions, decoding from the archive keys, a posted object against a posted value,
    /// a subclass, the descriptions, removal by name and object, a block released by its
    /// removal, two threads, and the weak references the center loads only outside its lock.
    func testSendersEqualityConversionsRemovalAndThreads() throws {
        try expectChecks(74, of: try FrameworkBuild.made().program("Notifications", in: notificationPrograms))
    }

    /// A queued block can post to the same serial queue and is gone after removal.
    func testQueuedDeliveryAndNestedPost() throws {
        let program = try FrameworkBuild.made().program("Notifications", in: notificationPrograms)
        let ended = try executeProgram([program.path, "queue"])
        XCTAssertFalse(ended.signalled)
        XCTAssertEqual(ended.status, 0)
        XCTAssertEqual(ended.errors, "")
        XCTAssertEqual(ended.output, "checks: 3\n")
    }

    /// Typed messages: buffers of no or a negative size, and a released iterator.
    func testMessageBufferSizesAndIteratorRelease() throws {
        try expectChecks(5, of: try FrameworkBuild.made().program("Messages", in: notificationPrograms))
    }

    /// A post off the main actor that reaches an observer of it ends the process.
    func testPostOffTheMainActorToItsObserverEndsTheProcess() throws {
        let program = try FrameworkBuild.made().program("Messages", in: notificationPrograms)
        let ended = try executeProgram([program.path, "offmain"])
        XCTAssertTrue(ended.signalled)
        XCTAssertEqual(ended.output, "delivered\n")
    }

    /// The declarations have the documented types, and what the documentation makes
    /// impossible does not build.
    func testDeclarationsHaveTheDocumentedSwiftTypes() throws {
        let frameworks = try FrameworkBuild.made()
        let accepted = try frameworks.typeCheck("""
            import Foundation
            final class Target: NSObject { @objc func take(_ note: Notification) {} }
            let name: Notification.Name = NSNotification.Name("a")
            let center: NotificationCenter = .default
            let token: any NSObjectProtocol = center.addObserver(forName: name, object: nil, queue: nil) { (_: Notification) in }
            center.addObserver(forName: nil, object: nil, queue: nil as OperationQueue?) { _ in }
            center.addObserver(Target(), selector: #selector(Target.take(_:)), name: nil, object: nil)
            center.removeObserver(token, name: name, object: nil)
            center.removeObserver(token)
            var value = Notification(name: name)
            value.object = 1
            value.userInfo = ["k": 1]
            center.post(value)
            center.post(name: name, object: nil)
            center.post(name: name, object: nil, userInfo: [1: 2])
            let object: NSNotification = value as NSNotification
            let back: Notification = object as Notification
            let fields: (NSNotification.Name, Any?, [AnyHashable: Any]?) = (object.name, object.object, object.userInfo)
            let copy: Any = object.copy()
            let keys: Set<AnyHashable> = [object, back]
            let text: String = value.description + object.description + center.debugDescription
            let reference: Notification.ReferenceType.Type = NSNotification.self
            _ = (fields, copy, keys, text, reference, NSNotification(name: name, object: nil), Mirror(reflecting: value))

            """, name: "notification-accepted")
        XCTAssertEqual(accepted.status, 0, accepted.everything)
        for (label, line, message) in [("plain-init", "_ = NSNotification()", "error:"),
                                       ("assign-name", "NSNotification(name: NSNotification.Name(\"a\"), object: nil).name = NSNotification.Name(\"b\")", "error:"),
                                       ("name-string", "let name: Notification.Name = \"a\"", "error:")] {
            let ended = try frameworks.typeCheck("import Foundation\n\(line)\n", name: "notification-refused-\(label)")
            XCTAssertEqual(ended.status, 1, "\(line)\n\(ended.everything)")
            XCTAssertTrue(ended.errors.contains(message), "\(line)\n\(ended.errors)")
        }
    }
}
