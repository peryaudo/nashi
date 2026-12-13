// SPDX-License-Identifier: Apache-2.0
// Secure archive of an object that supports secure coding and names as classForCoder a
// superclass whose supportsSecureCoding is false.
import Foundation
import ProbeKit

class MeasurementUnsupportedReplacementBase: NSObject, NSSecureCoding {
    class var supportsSecureCoding: Bool { false }
    override init() { super.init() }
    required init?(coder: NSCoder) { super.init() }
    func encode(with coder: NSCoder) {}
}

final class MeasurementUnsupportedReplacementChild: MeasurementUnsupportedReplacementBase {
    override class var supportsSecureCoding: Bool { true }
    override var classForCoder: AnyClass { MeasurementUnsupportedReplacementBase.self }
}

func probe_Foundation_Measurement_secure_replaced_class_unsupported(_ r: Recorder) {
    let object = MeasurementUnsupportedReplacementChild()
    let archiverClass: AnyClass? = object.classForKeyedArchiver
    r.record("archiverClassIsReplacement", archiverClass.map { ObjectIdentifier($0) == ObjectIdentifier(MeasurementUnsupportedReplacementBase.self) } ?? false)
    r.record("subclassSupports", MeasurementUnsupportedReplacementChild.supportsSecureCoding)
    r.record("replacementSupports", MeasurementUnsupportedReplacementBase.supportsSecureCoding)
    do {
        _ = try NSKeyedArchiver.archivedData(withRootObject: object, requiringSecureCoding: true)
        r.record("archived", true)
    } catch {
        let ns = error as NSError
        r.record("error", ["domain": ns.domain, "code": ns.code] as [String: Any])
    }
}
