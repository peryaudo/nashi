// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

/// An error as its domain and code only.
private func errorInfo(_ error: any Error) -> [String: Any] {
    let ns = error as NSError
    return ["domain": ns.domain, "code": ns.code]
}

private func bits(_ x: Double) -> String { x.isNaN ? "nan" : String(x.bitPattern, radix: 16) }

func probe_Foundation_Measurement_linear_coder_round_trip(_ r: Recorder) {
    let original = UnitConverterLinear(coefficient: 2, constant: 3)
    do {
        let data = try NSKeyedArchiver.archivedData(withRootObject: original, requiringSecureCoding: true)
        let top = try? PropertyListSerialization.propertyList(from: data, options: [], format: nil) as? [String: Any]
        let objects = (top?["$objects"] as? [Any]) ?? []
        let dictionary = objects.compactMap { $0 as? [String: Any] }.first { $0["NS.coefficient"] != nil }
        r.record("keys", dictionary.map { $0.keys.sorted() })
        let read = try NSKeyedUnarchiver.unarchivedObject(ofClasses: [UnitConverterLinear.self] as [AnyClass], from: data) as? UnitConverterLinear
        r.record("read", read != nil)
        r.record("coefficient", read.map { bits($0.coefficient) })
        r.record("constant", read.map { bits($0.constant) })
    } catch {
        r.record("error", errorInfo(error))
    }
}
