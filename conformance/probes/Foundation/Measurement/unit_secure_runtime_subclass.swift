// SPDX-License-Identifier: Apache-2.0
// A subclass of Unit made with the Objective-C runtime adds no method: records that it shares
// Unit's coder initializer and secure coding getter, then whether a secure archive is created.
import Foundation
import ObjectiveC
import ProbeKit

private func sameImplementation(_ first: Method?, _ second: Method?) -> Bool {
    guard let first, let second else { return false }
    return method_getImplementation(first) == method_getImplementation(second)
}

/// An error as its domain and code only.
private func errorInfo(_ error: any Error) -> [String: Any] {
    let ns = error as NSError
    return ["domain": ns.domain, "code": ns.code]
}

func probe_Foundation_Measurement_unit_secure_runtime_subclass(_ r: Recorder) {
    guard let child: AnyClass = objc_allocateClassPair(Unit.self, "NashiMeasurementRuntimeUnit", 0) else {
        r.record("allocated", false)
        return
    }
    objc_registerClassPair(child)
    let initializer = NSSelectorFromString("initWithCoder:")
    r.record("sameInitializer", sameImplementation(class_getInstanceMethod(child, initializer),
                                                   class_getInstanceMethod(Unit.self, initializer)))
    let getter = NSSelectorFromString("supportsSecureCoding")
    r.record("sameSupportsGetter", sameImplementation(class_getClassMethod(child, getter),
                                                      class_getClassMethod(Unit.self, getter)))
    let unit = Unit(symbol: "tick")
    _ = object_setClass(unit, child)
    r.record("isRuntimeClass", object_getClass(unit).map { $0 == child })
    do {
        _ = try NSKeyedArchiver.archivedData(withRootObject: unit, requiringSecureCoding: true)
        r.record("archived", true)
    } catch {
        r.record("error", errorInfo(error))
    }
}
