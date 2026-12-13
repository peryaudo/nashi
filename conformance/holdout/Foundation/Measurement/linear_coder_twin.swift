// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

/// An error as its domain and code only.
private func errorInfo(_ error: any Error) -> [String: Any] {
    let ns = error as NSError
    return ["domain": ns.domain, "code": ns.code]
}

private func bits(_ x: Double) -> String { x.isNaN ? "nan" : String(x.bitPattern, radix: 16) }

func probe_Foundation_Measurement_linear_coder_twin(_ r: Recorder) {
    r.record("supports", UnitConverterLinear.supportsSecureCoding)
    let original = UnitConverterLinear(coefficient: .infinity, constant: -40.5)
    do {
        let data = try NSKeyedArchiver.archivedData(withRootObject: original, requiringSecureCoding: true)
        let read = try NSKeyedUnarchiver.unarchivedObject(ofClasses: [UnitConverterLinear.self] as [AnyClass], from: data) as? UnitConverterLinear
        r.record("coefficient", read.map { bits($0.coefficient) })
        r.record("constant", read.map { bits($0.constant) })
    } catch {
        r.record("error", errorInfo(error))
    }
}
