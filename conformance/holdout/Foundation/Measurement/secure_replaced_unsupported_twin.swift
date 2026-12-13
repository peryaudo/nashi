// SPDX-License-Identifier: Apache-2.0
// Secure archive of a second-level subclass whose classForCoder does not support secure coding.
import Foundation
import ProbeKit

class MeasurementTwinUnsupportedBase: NSObject, NSSecureCoding {
    class var supportsSecureCoding: Bool { false }
    override init() { super.init() }
    required init?(coder: NSCoder) { super.init() }
    func encode(with coder: NSCoder) {}
}

class MeasurementTwinUnsupportedMiddle: MeasurementTwinUnsupportedBase {}

final class MeasurementTwinUnsupportedChild: MeasurementTwinUnsupportedMiddle {
    override class var supportsSecureCoding: Bool { true }
    override var classForCoder: AnyClass { MeasurementTwinUnsupportedBase.self }
}

func probe_Foundation_Measurement_secure_replaced_unsupported_twin(_ r: Recorder) {
    let object = MeasurementTwinUnsupportedChild()
    let archiverClass: AnyClass? = object.classForKeyedArchiver
    r.record("archiverClassIsReplacement", archiverClass.map { ObjectIdentifier($0) == ObjectIdentifier(MeasurementTwinUnsupportedBase.self) } ?? false)
    r.record("subclassSupports", MeasurementTwinUnsupportedChild.supportsSecureCoding)
    r.record("replacementSupports", MeasurementTwinUnsupportedBase.supportsSecureCoding)
    do {
        _ = try NSKeyedArchiver.archivedData(withRootObject: object, requiringSecureCoding: true)
        r.record("archived", true)
    } catch {
        let ns = error as NSError
        r.record("error", ["domain": ns.domain, "code": ns.code] as [String: Any])
    }
}
