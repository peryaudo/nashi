// SPDX-License-Identifier: Apache-2.0
// Secure archive of an NSNumber subclass with its own initWithCoder: and no supportsSecureCoding
// override. The class is made with the Objective-C runtime from another class's methods, since
// a Swift subclass with its own init(coder:) would also have to declare NSNumber's literal ones.
import Foundation
import ObjectiveC
import ProbeKit

final class MeasurementNumberDonor: NSObject {
    nonisolated(unsafe) private static let type: UnsafePointer<CChar> = {
        let text = UnsafeMutablePointer<CChar>.allocate(capacity: 2)
        text[0] = 113 // "q"
        text[1] = 0
        return UnsafePointer(text)
    }()

    @objc(initWithCoder:) func donatedInitializer(_ coder: NSCoder) -> AnyObject? { nil }
    @objc(encodeWithCoder:) func donatedEncode(_ coder: NSCoder) {}
    @objc(objCType) func donatedType() -> UnsafePointer<CChar> { MeasurementNumberDonor.type }
    @objc(getValue:) func donatedGet(_ value: UnsafeMutableRawPointer) {
        value.storeBytes(of: Int64(7), as: Int64.self)
    }
    @objc(longLongValue) func donatedLongLong() -> Int64 { 7 }
    @objc(integerValue) func donatedInteger() -> Int { 7 }
    @objc(doubleValue) func donatedDouble() -> Double { 7 }
}

func probe_Foundation_Measurement_secure_cluster_number_own_coder(_ r: Recorder) {
    guard let child: AnyClass = objc_allocateClassPair(NSNumber.self, "NashiMeasurementClusterNumber", 0) else {
        r.record("allocated", false)
        return
    }
    for name in ["initWithCoder:", "encodeWithCoder:", "objCType", "getValue:", "longLongValue", "integerValue", "doubleValue"] {
        let selector = NSSelectorFromString(name)
        guard let donor = class_getInstanceMethod(MeasurementNumberDonor.self, selector),
              class_addMethod(child, selector, method_getImplementation(donor), method_getTypeEncoding(donor)) else {
            r.record("added", false)
            return
        }
    }
    objc_registerClassPair(child)
    let initializer = NSSelectorFromString("initWithCoder:")
    if let own = class_getInstanceMethod(child, initializer),
       let inherited = class_getInstanceMethod(NSNumber.self, initializer) {
        r.record("ownInitializer", method_getImplementation(own) != method_getImplementation(inherited))
    }
    r.record("subclassSupports", (child as? any NSSecureCoding.Type)?.supportsSecureCoding ?? false)
    guard let number = class_createInstance(child, 0) as? NSNumber else {
        r.record("instance", false)
        return
    }
    do {
        _ = try NSKeyedArchiver.archivedData(withRootObject: number, requiringSecureCoding: true)
        r.record("archived", true)
    } catch {
        let ns = error as NSError
        r.record("error", ["domain": ns.domain, "code": ns.code] as [String: Any])
    }
}
