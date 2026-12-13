// SPDX-License-Identifier: Apache-2.0
// N14: chain of the copy of that block, and whether copy gives the same object.
// The block is the completion handler Swift builds to call an async @objc protocol requirement. The
// method is added with class_addMethod and takes the block as a raw pointer, so nothing copies it first.
import Foundation
import ProbeKit

@objc private protocol Callee {
    @objc(runWithCompletionHandler:) func run() async
}

private final class Box: @unchecked Sendable {
    let callee: any Callee
    init(_ callee: any Callee) { self.callee = callee }
}

private final class Sink: NSObject {}

nonisolated(unsafe) private var copyChain: [String] = []
nonisolated(unsafe) private var same = false
nonisolated(unsafe) private var done = false

private func chainNames(_ o: AnyObject) -> [String] {
    var out: [String] = []
    var c: AnyClass = type(of: o)
    out.append(NSStringFromClass(c))
    while true {
        guard let t = c as? NSObject.Type else { out.append("<not NSObject>"); break }
        guard let s = t.superclass() else { break }
        out.append(NSStringFromClass(s))
        c = s
    }
    return out
}

private let method: @convention(c) (AnyObject, Selector, UnsafeMutableRawPointer) -> Void = { _, _, block in
    let o = unsafeBitCast(block, to: AnyObject.self)
    let c = (o as! NSObject).copy() as AnyObject
    copyChain = chainNames(c)
    same = c === o
    unsafeBitCast(block, to: (@convention(block) () -> Void).self)()
}

func probe_Foundation_BlockClasses_n14_copy_uncopied_block(_ r: Recorder) {
    let added = class_addMethod(Sink.self, NSSelectorFromString("runWithCompletionHandler:"),
                                unsafeBitCast(method, to: IMP.self), "v@:@?")
    r.record("added", added)
    let box = Box(unsafeBitCast(Sink() as AnyObject, to: (any Callee).self))
    Task {
        await box.callee.run()
        done = true
    }
    r.record("finished", ProbeRunLoop.run(until: { done }, timeout: 0.3))
    r.record("copyChain", copyChain)
    r.record("same", same)
}
