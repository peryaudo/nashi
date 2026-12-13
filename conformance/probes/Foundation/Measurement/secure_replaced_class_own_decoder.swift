// SPDX-License-Identifier: Apache-2.0
// Secure archive of an object that passes the override requirement itself and names as
// classForCoder a superclass with its own init(coder:) and only inherited supportsSecureCoding.
import Foundation
import ProbeKit

class MeasurementDecoderReplacementRoot: NSObject, NSSecureCoding {
    class var supportsSecureCoding: Bool { true }
    override init() { super.init() }
    required init?(coder: NSCoder) { super.init() }
    func encode(with coder: NSCoder) {}
}

class MeasurementDecoderReplacement: MeasurementDecoderReplacementRoot {
    override init() { super.init() }
    required init?(coder: NSCoder) { super.init(coder: coder) }
}

final class MeasurementDecoderReplacementLeaf: MeasurementDecoderReplacement {
    override init() { super.init() }
    required init?(coder: NSCoder) { super.init(coder: coder) }
    override class var supportsSecureCoding: Bool { true }
    override var classForCoder: AnyClass { MeasurementDecoderReplacement.self }
}

func probe_Foundation_Measurement_secure_replaced_class_own_decoder(_ r: Recorder) {
    let object = MeasurementDecoderReplacementLeaf()
    let archiverClass: AnyClass? = object.classForKeyedArchiver
    r.record("archiverClassIsReplacement", archiverClass.map { ObjectIdentifier($0) == ObjectIdentifier(MeasurementDecoderReplacement.self) } ?? false)
    r.record("subclassSupports", MeasurementDecoderReplacementLeaf.supportsSecureCoding)
    r.record("replacementSupports", MeasurementDecoderReplacement.supportsSecureCoding)
    do {
        _ = try NSKeyedArchiver.archivedData(withRootObject: object, requiringSecureCoding: true)
        r.record("archived", true)
    } catch {
        let ns = error as NSError
        r.record("error", ["domain": ns.domain, "code": ns.code] as [String: Any])
    }
}
