// SPDX-License-Identifier: Apache-2.0
// R4: responds(to:) of class objects, through a cast to NSObjectProtocol.
import Foundation
import ProbeKit

private final class Sub: NSObject {
    @objc func greet() {}
    @objc class func classHello() {}
}

func probe_Foundation_NSObject_r4_class_responds(_ r: Recorder) {
    guard let c = (Sub.self as AnyObject) as? NSObjectProtocol else {
        r.record("cast_succeeds", false)
        return
    }
    r.record("cast_succeeds", true)
    r.record("new", c.responds(to: Selector("new")))
    r.record("alloc", c.responds(to: Selector("alloc")))
    r.record("description", c.responds(to: Selector("description")))
    r.record("greet", c.responds(to: Selector("greet")))
    r.record("classHello", c.responds(to: Selector("classHello")))
}
