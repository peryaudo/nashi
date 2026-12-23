// SPDX-License-Identifier: Apache-2.0

// Transactions: docs/spec/QuartzCore/CATransaction.md.
import Foundation
internal import NashiRuntime

public typealias CFTimeInterval = Double

open class CATransaction: NSObject {
    open class func begin() { nashiUnimplemented("CATransaction.begin()") }
    open class func commit() { nashiUnimplemented("CATransaction.commit()") }
    open class func flush() { nashiUnimplemented("CATransaction.flush()") }
    open class func lock() { nashiUnimplemented("CATransaction.lock()") }
    open class func unlock() { nashiUnimplemented("CATransaction.unlock()") }

    open class func animationDuration() -> CFTimeInterval {
        nashiUnimplemented("CATransaction.animationDuration()")
    }
    open class func setAnimationDuration(_ dur: CFTimeInterval) {
        nashiUnimplemented("CATransaction.setAnimationDuration(_:)")
    }
    open class func animationTimingFunction() -> CAMediaTimingFunction? {
        nashiUnimplemented("CATransaction.animationTimingFunction()")
    }
    open class func setAnimationTimingFunction(_ function: CAMediaTimingFunction?) {
        nashiUnimplemented("CATransaction.setAnimationTimingFunction(_:)")
    }
    open class func disableActions() -> Bool { nashiUnimplemented("CATransaction.disableActions()") }
    open class func setDisableActions(_ flag: Bool) { nashiUnimplemented("CATransaction.setDisableActions(_:)") }
    open class func completionBlock() -> (() -> Void)? { nashiUnimplemented("CATransaction.completionBlock()") }
    open class func setCompletionBlock(_ block: (() -> Void)?) {
        nashiUnimplemented("CATransaction.setCompletionBlock(_:)")
    }

    open class func value(forKey key: String) -> Any? { nashiUnimplemented("CATransaction.value(forKey:)") }
    open class func setValue(_ anObject: Any?, forKey key: String) {
        nashiUnimplemented("CATransaction.setValue(_:forKey:)")
    }
}

public var kCATransactionAnimationDuration: String { nashiUnimplemented("kCATransactionAnimationDuration") }
public var kCATransactionDisableActions: String { nashiUnimplemented("kCATransactionDisableActions") }
public var kCATransactionAnimationTimingFunction: String {
    nashiUnimplemented("kCATransactionAnimationTimingFunction")
}
public var kCATransactionCompletionBlock: String { nashiUnimplemented("kCATransactionCompletionBlock") }
