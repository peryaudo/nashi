// SPDX-License-Identifier: Apache-2.0
// A class made with the Objective-C runtime adds no method, so it shares its superclass's coder
// initializer and secure coding getter: records that, then whether a secure archive is created.
import Foundation
import ObjectiveC
import ProbeKit

class MeasurementRuntimeBase: NSObject, NSSecureCoding {
    class var supportsSecureCoding: Bool { true }
    let count: Int
    init(count: Int) {
        self.count = count
        super.init()
    }
    required init?(coder: NSCoder) {
        count = coder.decodeInteger(forKey: "count")
        super.init()
    }
    func encode(with coder: NSCoder) {
        coder.encode(count, forKey: "count")
    }
}

private func sameImplementation(_ first: Method?, _ second: Method?) -> Bool {
    guard let first, let second else { return false }
    return method_getImplementation(first) == method_getImplementation(second)
}

/// An error as its domain and code only.
private func errorInfo(_ error: any Error) -> [String: Any] {
    let ns = error as NSError
    return ["domain": ns.domain, "code": ns.code]
}

func probe_Foundation_Measurement_secure_runtime_subclass_coder_base(_ r: Recorder) {
    guard let child: AnyClass = objc_allocateClassPair(MeasurementRuntimeBase.self, "NashiMeasurementRuntimeBaseChild", 0) else {
        r.record("allocated", false)
        return
    }
    objc_registerClassPair(child)
    let initializer = NSSelectorFromString("initWithCoder:")
    r.record("sameInitializer", sameImplementation(class_getInstanceMethod(child, initializer),
                                                   class_getInstanceMethod(MeasurementRuntimeBase.self, initializer)))
    let getter = NSSelectorFromString("supportsSecureCoding")
    r.record("sameSupportsGetter", sameImplementation(class_getClassMethod(child, getter),
                                                      class_getClassMethod(MeasurementRuntimeBase.self, getter)))
    let object = MeasurementRuntimeBase(count: 7)
    _ = object_setClass(object, child)
    r.record("isRuntimeClass", object_getClass(object).map { $0 == child })
    do {
        _ = try NSKeyedArchiver.archivedData(withRootObject: object, requiringSecureCoding: true)
        r.record("archived", true)
    } catch {
        r.record("error", errorInfo(error))
    }
}
