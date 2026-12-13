// SPDX-License-Identifier: Apache-2.0
// C4: superclass of instances and classes.
import Foundation
import ProbeKit

private class Sub: NSObject {}
private final class SubSub: Sub {}
private final class Sibling: NSObject {}


func probe_Foundation_NSObject_c4_superclass(_ r: Recorder) {
    r.record("nsobject_instance_nil", NSObject().superclass == nil)
    r.record("sub_instance", Sub().superclass === NSObject.self)
    r.record("subsub_instance", SubSub().superclass === Sub.self)
    r.record("nsobject_class_nil", NSObject.superclass() == nil)
    r.record("subsub_class", SubSub.superclass() === Sub.self)
}
