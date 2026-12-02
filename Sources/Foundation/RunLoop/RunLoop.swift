// SPDX-License-Identifier: Apache-2.0
// The run loop class, its mode type, and the port class as far as a run loop names it, declared
// from https://developer.apple.com/documentation/foundation/runloop and the pages of its members
// (docs/spec/Foundation/RunLoop.md). The selectors are those of the Objective-C side of the same
// pages; a member whose signature names Date or RunLoop.Mode has none yet, since neither type
// converts to an Objective-C class. A result may be discarded, as the result of every method that
// Swift imports from Objective-C may.

import ObjectiveC
import FoundationEssentials
internal import NashiRuntime

@objc(NSRunLoop)
open class RunLoop: NSObject {
    @objc(currentRunLoop)
    open class var current: RunLoop { nashiUnimplemented("RunLoop.current") }

    @objc(mainRunLoop)
    open class var main: RunLoop { nashiUnimplemented("RunLoop.main") }

    open var currentMode: RunLoop.Mode? { nashiUnimplemented("RunLoop.currentMode") }

    @discardableResult
    open func limitDate(forMode mode: RunLoop.Mode) -> Date? {
        nashiUnimplemented("RunLoop.limitDate(forMode:)")
    }

    open func add(_ timer: Timer, forMode mode: RunLoop.Mode) {
        nashiUnimplemented("RunLoop.add(_:forMode:)")
    }

    open func add(_ aPort: Port, forMode mode: RunLoop.Mode) {
        nashiUnimplemented("RunLoop.add(_:forMode:)")
    }

    open func remove(_ aPort: Port, forMode mode: RunLoop.Mode) {
        nashiUnimplemented("RunLoop.remove(_:forMode:)")
    }

    @objc
    open func run() {
        nashiUnimplemented("RunLoop.run()")
    }

    @discardableResult
    open func run(mode: RunLoop.Mode, before limitDate: Date) -> Bool {
        nashiUnimplemented("RunLoop.run(mode:before:)")
    }

    open func run(until limitDate: Date) {
        nashiUnimplemented("RunLoop.run(until:)")
    }

    open func acceptInput(forMode mode: RunLoop.Mode, before limitDate: Date) {
        nashiUnimplemented("RunLoop.acceptInput(forMode:before:)")
    }

    @objc(performBlock:)
    open func perform(_ block: @escaping @Sendable () -> Void) {
        nashiUnimplemented("RunLoop.perform(_:)")
    }

    open func perform(inModes modes: [RunLoop.Mode], block: @escaping @Sendable () -> Void) {
        nashiUnimplemented("RunLoop.perform(inModes:block:)")
    }

    open func perform(_ aSelector: Selector, target: Any, argument arg: Any?, order: Int, modes: [RunLoop.Mode]) {
        nashiUnimplemented("RunLoop.perform(_:target:argument:order:modes:)")
    }

    @objc(cancelPerformSelector:target:argument:)
    open func cancelPerform(_ aSelector: Selector, target: Any, argument arg: Any?) {
        nashiUnimplemented("RunLoop.cancelPerform(_:target:argument:)")
    }

    @objc(cancelPerformSelectorsWithTarget:)
    open func cancelPerformSelectors(withTarget target: Any) {
        nashiUnimplemented("RunLoop.cancelPerformSelectors(withTarget:)")
    }
}

extension RunLoop {
    public struct Mode: RawRepresentable, Equatable, Hashable, Sendable {
        public var rawValue: String { nashiUnimplemented("RunLoop.Mode.rawValue") }

        public init(_ rawValue: String) {
            nashiUnimplemented("RunLoop.Mode.init(_:)")
        }

        public init(rawValue: String) {
            nashiUnimplemented("RunLoop.Mode.init(rawValue:)")
        }

        public static func == (lhs: RunLoop.Mode, rhs: RunLoop.Mode) -> Bool {
            nashiUnimplemented("RunLoop.Mode.==(_:_:)")
        }

        public func hash(into hasher: inout Hasher) {
            nashiUnimplemented("RunLoop.Mode.hash(into:)")
        }

        public static let `default`: RunLoop.Mode = { nashiUnimplemented("RunLoop.Mode.default") }()

        public static let common: RunLoop.Mode = { nashiUnimplemented("RunLoop.Mode.common") }()
    }
}

// https://developer.apple.com/documentation/foundation/port: the class alone, as the type of the
// two members of RunLoop that take a port. Its own members are not declared.
@objc(NSPort)
open class Port: NSObject {
    public override init() {
        nashiUnimplemented("Port.init()")
    }
}
