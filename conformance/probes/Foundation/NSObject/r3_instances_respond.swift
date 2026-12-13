// SPDX-License-Identifier: Apache-2.0
// R3: instancesRespond(to:) of NSObject and a subclass.
import Foundation
import ProbeKit

private final class Sub: NSObject {
    @objc func greet() {}
}

func probe_Foundation_NSObject_r3_instances_respond(_ r: Recorder) {
    r.record("sub_greet", Sub.instancesRespond(to: #selector(Sub.greet)))
    r.record("nsobject_greet", NSObject.instancesRespond(to: Selector("greet")))
    r.record("nsobject_description", NSObject.instancesRespond(to: Selector("description")))
    r.record("nsobject_new", NSObject.instancesRespond(to: Selector("new")))
    r.record("nsobject_alloc", NSObject.instancesRespond(to: Selector("alloc")))
    r.record("sub_description", Sub.instancesRespond(to: Selector("description")))
    r.record("nil_selector", NSObject.instancesRespond(to: nil))
}
