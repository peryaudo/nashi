// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

final class MeasurementCoderScale: UnitConverterLinear, @unchecked Sendable {
    override init(coefficient: Double, constant: Double) {
        super.init(coefficient: coefficient, constant: constant)
    }
    required init?(coder: NSCoder) { super.init(coder: coder) }
}

/// An error as its domain and code only.
private func errorInfo(_ error: any Error) -> [String: Any] {
    let ns = error as NSError
    return ["domain": ns.domain, "code": ns.code]
}

func probe_Foundation_Measurement_linear_secure_inherited_support_own_coder(_ r: Recorder) {
    r.record("subclassSupports", MeasurementCoderScale.supportsSecureCoding)
    do {
        _ = try NSKeyedArchiver.archivedData(withRootObject: MeasurementCoderScale(coefficient: 2, constant: 3), requiringSecureCoding: true)
        r.record("archived", true)
    } catch {
        r.record("error", errorInfo(error))
    }
}
