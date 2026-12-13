// SPDX-License-Identifier: Apache-2.0
// classForCoder and classForKeyedArchiver of a second-level app subclass of Foundation classes.
import Foundation
import ObjectiveC
import ProbeKit

// The instances were never initialized, so they are kept alive and never deallocated.
nonisolated(unsafe) private var nashiMeasurementCoderTwinKept: [NSObject] = []

/// The given class as the subclass itself, its Foundation base, or else its name.
private func nashiMeasurementCoderTwinKind(_ answer: AnyClass?, own: AnyClass, base: AnyClass) -> String {
    guard let answer else { return "nil" }
    if ObjectIdentifier(answer) == ObjectIdentifier(own) { return "own" }
    if ObjectIdentifier(answer) == ObjectIdentifier(base) { return "base" }
    return NSStringFromClass(answer)
}

func probe_Foundation_Measurement_classforcoder_app_subclass_twin(_ r: Recorder) {
    let cases: [(String, AnyClass)] = [
        ("countedSet", NSCountedSet.self),
        ("number", NSNumber.self),
        ("mutableData", NSMutableData.self),
        ("mutableString", NSMutableString.self),
        ("set", NSSet.self),
    ]
    for (name, base) in cases {
        guard let middle: AnyClass = objc_allocateClassPair(base, "NashiMeasurementCoderTwinMiddle\(name)", 0) else {
            r.record("\(name).allocated", false)
            continue
        }
        objc_registerClassPair(middle)
        guard let child: AnyClass = objc_allocateClassPair(middle, "NashiMeasurementCoderTwinLeaf\(name)", 0) else {
            r.record("\(name).allocated", false)
            continue
        }
        objc_registerClassPair(child)
        guard let instance = class_createInstance(child, 0) as? NSObject else {
            r.record("\(name).instance", false)
            continue
        }
        nashiMeasurementCoderTwinKept.append(instance)
        let coderClass: AnyClass = instance.classForCoder
        r.record("\(name).coderClass", nashiMeasurementCoderTwinKind(coderClass, own: child, base: base))
        r.record("\(name).archiverClass", nashiMeasurementCoderTwinKind(instance.classForKeyedArchiver, own: child, base: base))
    }
}
