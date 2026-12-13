// SPDX-License-Identifier: Apache-2.0
// Secure archive of a subclass with its own init(coder:) and inherited supportsSecureCoding that
// names its superclass as classForCoder.
import Foundation
import ProbeKit

class MeasurementReplacedBase: NSObject, NSSecureCoding {
    class var supportsSecureCoding: Bool { true }
    override init() { super.init() }
    required init?(coder: NSCoder) { super.init() }
    func encode(with coder: NSCoder) {}
}

final class MeasurementReplacedChild: MeasurementReplacedBase {
    override init() { super.init() }
    required init?(coder: NSCoder) { super.init(coder: coder) }
    override var classForCoder: AnyClass { MeasurementReplacedBase.self }
}

func probe_Foundation_Measurement_secure_replaced_class_custom(_ r: Recorder) {
    let child = MeasurementReplacedChild()
    let archiverClass: AnyClass? = child.classForKeyedArchiver
    r.record("archiverClassIsBase", archiverClass.map { ObjectIdentifier($0) == ObjectIdentifier(MeasurementReplacedBase.self) } ?? false)
    r.record("subclassSupports", MeasurementReplacedChild.supportsSecureCoding)
    do {
        _ = try NSKeyedArchiver.archivedData(withRootObject: child, requiringSecureCoding: true)
        r.record("archived", true)
    } catch {
        let ns = error as NSError
        r.record("error", ["domain": ns.domain, "code": ns.code] as [String: Any])
    }
}
