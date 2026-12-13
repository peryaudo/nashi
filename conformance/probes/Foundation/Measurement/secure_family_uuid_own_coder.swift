// SPDX-License-Identifier: Apache-2.0
// Secure archive of an NSUUID subclass with its own initWithCoder: and inherited
// supportsSecureCoding, and whether NSUUID replaces the subclass with another class for keyed
// archiving. The class is made with the Objective-C runtime, so no initializer or primitive of
// NSUUID is involved; its encodeWithCoder: writes nothing.
import Foundation
import ObjectiveC
import ProbeKit

final class MeasurementSecureFamilyUuidOwnCoderDonor: NSObject {
    @objc(initWithCoder:) func donatedInitializer(_ coder: NSCoder) -> AnyObject? { nil }
    @objc(encodeWithCoder:) func donatedEncode(_ coder: NSCoder) {}
}

// The instance was never initialized, so it is kept alive and never deallocated.
nonisolated(unsafe) private var measurementSecureFamilyUuidOwnCoderKept: [NSObject] = []

func probe_Foundation_Measurement_secure_family_uuid_own_coder(_ r: Recorder) {
    guard let child: AnyClass = objc_allocateClassPair(NSUUID.self, "NashiSecureFamilyUuidOwnCoder", 0) else {
        r.record("allocated", false)
        return
    }
    for selectorName in ["initWithCoder:", "encodeWithCoder:"] {
        let selector = NSSelectorFromString(selectorName)
        guard let donor = class_getInstanceMethod(MeasurementSecureFamilyUuidOwnCoderDonor.self, selector),
              class_addMethod(child, selector, method_getImplementation(donor), method_getTypeEncoding(donor)) else {
            r.record("added", false)
            return
        }
    }
    objc_registerClassPair(child)
    let initializer = NSSelectorFromString("initWithCoder:")
    if let own = class_getInstanceMethod(child, initializer),
       let inherited = class_getInstanceMethod(NSUUID.self, initializer) {
        r.record("ownInitializer", method_getImplementation(own) != method_getImplementation(inherited))
    }
    r.record("subclassSupports", (child as? any NSSecureCoding.Type)?.supportsSecureCoding ?? false)
    guard let instance = class_createInstance(child, 0) as? NSObject else {
        r.record("instance", false)
        return
    }
    measurementSecureFamilyUuidOwnCoderKept.append(instance)
    let archiverClass: AnyClass? = instance.classForKeyedArchiver
    r.record("archiverClassIsOwn", archiverClass.map { ObjectIdentifier($0) == ObjectIdentifier(child) } ?? false)
    r.record("archiverClassIsBase", archiverClass.map { ObjectIdentifier($0) == ObjectIdentifier(NSUUID.self) } ?? false)
    do {
        _ = try NSKeyedArchiver.archivedData(withRootObject: instance, requiringSecureCoding: true)
        r.record("archived", true)
    } catch {
        let ns = error as NSError
        r.record("error", ["domain": ns.domain, "code": ns.code] as [String: Any])
    }
}
