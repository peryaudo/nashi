// SPDX-License-Identifier: Apache-2.0

// Transactions: docs/spec/QuartzCore/CATransaction.md.
import Foundation
internal import NashiRuntime

public typealias CFTimeInterval = Double

/// On the scale of the uptime, which in a session of `nashi run` is the virtual clock's
/// (docs/spec/NashiHost/VirtualClock.md).
public func CACurrentMediaTime() -> CFTimeInterval {
    ProcessInfo.processInfo.systemUptime
}

private final class CompletionBlock: @unchecked Sendable {
    let block: () -> Void
    init(_ block: @escaping () -> Void) { self.block = block }
    func schedule() { DispatchQueue.main.async { self.block() } }
}

// The transactions of one thread. The first scope may be the implicit one.
private final class TransactionStack: @unchecked Sendable {
    // A key present with nil hides the value of an enclosing scope.
    var scopes: [[String: Any?]] = []
    var hasImplicit = false
    // A flush inside an explicit transaction waits for the outermost commit.
    var flushPending = false
    // Numbers the implicit transactions, so that a commit queued for one leaves a later one open.
    var implicitNumber = 0
    var committing = false
    var retained: [AnyObject] = []

    static var current: TransactionStack {
        let dictionary = Thread.current.threadDictionary
        if let stack = dictionary["NashiTransactionStack"] as? TransactionStack { return stack }
        let stack = TransactionStack()
        dictionary["NashiTransactionStack"] = stack
        return stack
    }

    var explicitDepth: Int { scopes.count - (hasImplicit ? 1 : 0) }

    func openImplicit() {
        guard scopes.isEmpty else { return }
        scopes = [[:]]
        hasImplicit = true
        implicitNumber += 1
        let number = implicitNumber
        RunLoop.current.perform {
            if self.hasImplicit && self.implicitNumber == number { self.flush() }
        }
    }

    func commit() {
        guard let scope = scopes.popLast() else { return }
        completionBlock(of: scope)?.schedule()
        if scopes.isEmpty {
            hasImplicit = false
            commitTrees()
        } else if flushPending && explicitDepth == 0 {
            commit()
        }
    }

    func flush() {
        if explicitDepth > 0 {
            flushPending = hasImplicit
        } else if hasImplicit {
            commit()
        } else {
            commitTrees()
        }
    }

    private func commitTrees() {
        flushPending = false
        let held = retained
        retained = []
        if committing {
            // A commit made while laying out or drawing leaves its changes to the next one.
            openImplicit()
        } else if Thread.isMainThread {
            committing = true
            CATransaction.nashiCommitTrees?()
            committing = false
        }
        withExtendedLifetime(held) {}
    }

    func completionBlock(of scope: [String: Any?]) -> CompletionBlock? {
        scope[kCATransactionCompletionBlock].flatMap { $0 as? CompletionBlock }
    }

    func value(forKey key: String) -> Any? {
        for scope in scopes.reversed() {
            if let entry = scope[key] { return entry }
        }
        switch key {
        case kCATransactionAnimationDuration: return NSNumber(value: 0.25)
        case kCATransactionDisableActions: return NSNumber(value: false)
        default: return nil
        }
    }

    func set(_ value: Any?, forKey key: String) {
        openImplicit()
        scopes[scopes.count - 1].updateValue(value, forKey: key)
    }
}

open class CATransaction: NSObject {
    /// Lays out and draws what the shown windows hold; UIKit provides it.
    nonisolated(unsafe) package static var nashiCommitTrees: (() -> Void)?
    /// Records a change of a layer tree, which the next commit carries out.
    package static func nashiNeedsCommit() { TransactionStack.current.openImplicit() }
    /// The same for a property change, which a commit under way takes with it.
    static func nashiLayerChanged() {
        let stack = TransactionStack.current
        if !stack.committing { stack.openImplicit() }
    }
    /// Keeps the objects of a change alive until it is committed.
    static func nashiRetainUntilCommit(_ objects: [AnyObject]) {
        let stack = TransactionStack.current
        stack.openImplicit()
        stack.retained.append(contentsOf: objects)
    }

    open class func begin() { TransactionStack.current.scopes.append([:]) }
    open class func commit() { TransactionStack.current.commit() }
    open class func flush() { TransactionStack.current.flush() }

    private static let spinLock = NSRecursiveLock()
    open class func lock() { spinLock.lock() }
    open class func unlock() { spinLock.unlock() }

    open class func animationDuration() -> CFTimeInterval {
        (TransactionStack.current.value(forKey: kCATransactionAnimationDuration) as? NSNumber)?.doubleValue ?? 0
    }
    open class func setAnimationDuration(_ dur: CFTimeInterval) {
        TransactionStack.current.set(NSNumber(value: dur), forKey: kCATransactionAnimationDuration)
    }
    // The value is handed out as stored, whatever its class (wrong_type_timing).
    open class func animationTimingFunction() -> CAMediaTimingFunction? {
        TransactionStack.current.value(forKey: kCATransactionAnimationTimingFunction)
            .map { unsafeBitCast($0 as AnyObject, to: CAMediaTimingFunction.self) }
    }
    open class func setAnimationTimingFunction(_ function: CAMediaTimingFunction?) {
        TransactionStack.current.set(function, forKey: kCATransactionAnimationTimingFunction)
    }
    open class func disableActions() -> Bool {
        (TransactionStack.current.value(forKey: kCATransactionDisableActions) as? NSNumber)?.boolValue ?? false
    }
    open class func setDisableActions(_ flag: Bool) {
        TransactionStack.current.set(NSNumber(value: flag), forKey: kCATransactionDisableActions)
    }
    open class func completionBlock() -> (() -> Void)? {
        (TransactionStack.current.value(forKey: kCATransactionCompletionBlock) as? CompletionBlock)?.block
    }
    // A block that is replaced, also by nil, is called without waiting for the commit.
    open class func setCompletionBlock(_ block: (() -> Void)?) {
        let stack = TransactionStack.current
        let replaced = stack.scopes.last.flatMap { stack.completionBlock(of: $0) }
        stack.set(block.map { CompletionBlock($0) }, forKey: kCATransactionCompletionBlock)
        replaced?.schedule()
    }

    open override class func value(forKey key: String) -> Any? {
        // Handed out as a block, so that setValue(_:forKey:) takes it back.
        if key == kCATransactionCompletionBlock {
            return completionBlock().map { $0 as @convention(block) () -> Void }
        }
        return TransactionStack.current.value(forKey: key)
    }
    open override class func setValue(_ anObject: Any?, forKey key: String) {
        var stored = anObject
        switch key {
        case kCATransactionCompletionBlock:
            // The same as setCompletionBlock(_:) (completion_timing, completion_replaced).
            // A block arrives from Objective-C dispatch as its object, which no cast turns
            // into a function; its class says what it is.
            setCompletionBlock(anObject.map { object -> () -> Void in
                let block = object as AnyObject
                guard let blockClass = NSClassFromString("NSBlock"), block.isKind(of: blockClass) else {
                    nashiUnimplemented("CATransaction.setValue(_:forKey:) of what is not a block")
                }
                return unsafeBitCast(block, to: (@convention(block) () -> Void).self)
            })
            return
        case kCATransactionAnimationDuration:
            if let anObject {
                if let number = anObject as? NSNumber {
                    stored = NSNumber(value: number.doubleValue)
                } else if let string = anObject as? String {
                    stored = NSNumber(value: (string as NSString).doubleValue)
                } else {
                    nashiUnimplemented("CATransaction.setValue(_:forKey:) of this duration")
                }
            }
        case kCATransactionDisableActions:
            precondition(anObject == nil || anObject is NSNumber,
                         "The value for disableActions must answer charValue")
        default:
            break
        }
        TransactionStack.current.set(stored, forKey: key)
    }
}

public let kCATransactionAnimationDuration: String = "animationDuration"
public let kCATransactionDisableActions: String = "disableActions"
public let kCATransactionAnimationTimingFunction: String = "animationTimingFunction"
public let kCATransactionCompletionBlock: String = "completionBlock"
