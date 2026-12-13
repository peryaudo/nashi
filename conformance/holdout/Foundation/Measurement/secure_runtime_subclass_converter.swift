// SPDX-License-Identifier: Apache-2.0
// As the public runtime-subclass probes, with a subclass of UnitConverterLinear.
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

func probe_Foundation_Measurement_secure_runtime_subclass_converter(_ r: Recorder) {
    guard let child: AnyClass = objc_allocateClassPair(UnitConverterLinear.self, "NashiMeasurementRuntimeConverter", 0) else {
        r.record("allocated", false)
        return
    }
    objc_registerClassPair(child)
    let initializer = NSSelectorFromString("initWithCoder:")
    r.record("sameInitializer", sameImplementation(class_getInstanceMethod(child, initializer),
                                                   class_getInstanceMethod(UnitConverterLinear.self, initializer)))
    let getter = NSSelectorFromString("supportsSecureCoding")
    r.record("sameSupportsGetter", sameImplementation(class_getClassMethod(child, getter),
                                                      class_getClassMethod(UnitConverterLinear.self, getter)))
    let converter = UnitConverterLinear(coefficient: 4, constant: -1)
    _ = object_setClass(converter, child)
    r.record("isRuntimeClass", object_getClass(converter).map { $0 == child })
    do {
        _ = try NSKeyedArchiver.archivedData(withRootObject: converter, requiringSecureCoding: true)
        r.record("archived", true)
    } catch {
        r.record("error", errorInfo(error))
    }
}
