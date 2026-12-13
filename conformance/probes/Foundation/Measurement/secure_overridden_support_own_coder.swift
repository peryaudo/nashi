// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

class MeasurementOverrideBase: NSObject, NSSecureCoding {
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

final class MeasurementOverrideChild: MeasurementOverrideBase {
    override class var supportsSecureCoding: Bool { true }
    override init(count: Int) { super.init(count: count) }
    required init?(coder: NSCoder) { super.init(coder: coder) }
}

/// An error as its domain and code only.
private func errorInfo(_ error: any Error) -> [String: Any] {
    let ns = error as NSError
    return ["domain": ns.domain, "code": ns.code]
}

func probe_Foundation_Measurement_secure_overridden_support_own_coder(_ r: Recorder) {
    r.record("subclassSupports", MeasurementOverrideChild.supportsSecureCoding)
    do {
        _ = try NSKeyedArchiver.archivedData(withRootObject: MeasurementOverrideChild(count: 7), requiringSecureCoding: true)
        r.record("archived", true)
    } catch {
        r.record("error", errorInfo(error))
    }
}
