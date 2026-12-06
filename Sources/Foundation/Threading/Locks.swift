// SPDX-License-Identifier: Apache-2.0
// The locking protocol and the three lock classes, declared from
// https://developer.apple.com/documentation/foundation/nslocking,
// https://developer.apple.com/documentation/foundation/nslock,
// https://developer.apple.com/documentation/foundation/nsrecursivelock,
// https://developer.apple.com/documentation/foundation/nscondition and the pages of their members
// (docs/spec/Foundation/Threading.md). The selectors are those of the Objective-C side of the
// same pages; the members whose signature names `Date` have none, since the type converts to no
// Objective-C class yet.

import ObjectiveC
import FoundationEssentials
internal import NashiRuntime

@objc
public protocol NSLocking {
    @objc(lock)
    func lock()

    @objc(unlock)
    func unlock()
}

extension NSLocking {
    public func withLock<R>(_ body: () throws -> R) rethrows -> R {
        nashiUnimplemented("NSLocking.withLock(_:)")
    }
}

@objc(NSLock)
open class NSLock: NSObject, NSLocking, @unchecked Sendable {
    @objc(lock)
    open func lock() {
        nashiUnimplemented("NSLocking.lock()")
    }

    @objc(unlock)
    open func unlock() {
        nashiUnimplemented("NSLocking.unlock()")
    }

    @objc(tryLock)
    open func `try`() -> Bool {
        nashiUnimplemented("NSLock.try()")
    }

    open func lock(before limit: Date) -> Bool {
        nashiUnimplemented("NSLock.lock(before:)")
    }

    @objc(name)
    open var name: String? {
        get { nashiUnimplemented("NSLock.name") }
        @objc(setName:) set { nashiUnimplemented("NSLock.name") }
    }
}

@objc(NSRecursiveLock)
open class NSRecursiveLock: NSObject, NSLocking, @unchecked Sendable {
    @objc(lock)
    open func lock() {
        nashiUnimplemented("NSLocking.lock()")
    }

    @objc(unlock)
    open func unlock() {
        nashiUnimplemented("NSLocking.unlock()")
    }

    @objc(tryLock)
    open func `try`() -> Bool {
        nashiUnimplemented("NSRecursiveLock.try()")
    }

    open func lock(before limit: Date) -> Bool {
        nashiUnimplemented("NSRecursiveLock.lock(before:)")
    }

    @objc(name)
    open var name: String? {
        get { nashiUnimplemented("NSRecursiveLock.name") }
        @objc(setName:) set { nashiUnimplemented("NSRecursiveLock.name") }
    }
}

@objc(NSCondition)
open class NSCondition: NSObject, NSLocking, @unchecked Sendable {
    @objc(lock)
    open func lock() {
        nashiUnimplemented("NSLocking.lock()")
    }

    @objc(unlock)
    open func unlock() {
        nashiUnimplemented("NSLocking.unlock()")
    }

    @objc(wait)
    open func wait() {
        nashiUnimplemented("NSCondition.wait()")
    }

    open func wait(until limit: Date) -> Bool {
        nashiUnimplemented("NSCondition.wait(until:)")
    }

    @objc(signal)
    open func signal() {
        nashiUnimplemented("NSCondition.signal()")
    }

    @objc(broadcast)
    open func broadcast() {
        nashiUnimplemented("NSCondition.broadcast()")
    }

    @objc(name)
    open var name: String? {
        get { nashiUnimplemented("NSCondition.name") }
        @objc(setName:) set { nashiUnimplemented("NSCondition.name") }
    }
}
