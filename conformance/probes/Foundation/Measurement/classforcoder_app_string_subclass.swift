// SPDX-License-Identifier: Apache-2.0
// classForCoder and classForKeyedArchiver of an app subclass of NSString and NSMutableString. The subclass is made with
// the Objective-C runtime and adds no method, so no initializer or primitive is involved.
import Foundation
import ObjectiveC
import ProbeKit

// The instances were never initialized, so they are kept alive and never deallocated.
nonisolated(unsafe) private var nashiMeasurementCoderStringKept: [NSObject] = []

/// The given class as the subclass itself, its Foundation base, or else its name.
private func nashiMeasurementCoderStringKind(_ answer: AnyClass?, own: AnyClass, base: AnyClass) -> String {
    guard let answer else { return "nil" }
    if ObjectIdentifier(answer) == ObjectIdentifier(own) { return "own" }
    if ObjectIdentifier(answer) == ObjectIdentifier(base) { return "base" }
    return NSStringFromClass(answer)
}

func probe_Foundation_Measurement_classforcoder_app_string_subclass(_ r: Recorder) {
    let cases: [(String, AnyClass)] = [
        ("string", NSString.self),
        ("mutableString", NSMutableString.self),
    ]
    for (name, base) in cases {
        guard let child: AnyClass = objc_allocateClassPair(base, "NashiMeasurementCoderString\(name)", 0) else {
            r.record("\(name).allocated", false)
            continue
        }
        objc_registerClassPair(child)
        guard let instance = class_createInstance(child, 0) as? NSObject else {
            r.record("\(name).instance", false)
            continue
        }
        nashiMeasurementCoderStringKept.append(instance)
        let coderClass: AnyClass = instance.classForCoder
        r.record("\(name).coderClass", nashiMeasurementCoderStringKind(coderClass, own: child, base: base))
        r.record("\(name).archiverClass", nashiMeasurementCoderStringKind(instance.classForKeyedArchiver, own: child, base: base))
    }
}
