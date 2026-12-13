// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

class MeasurementTwinBase: NSObject, NSSecureCoding {
    class var supportsSecureCoding: Bool { true }
    let size: Int
    init(size: Int) {
        self.size = size
        super.init()
    }
    required init?(coder: NSCoder) {
        size = coder.decodeInteger(forKey: "size")
        super.init()
    }
    func encode(with coder: NSCoder) {
        coder.encode(size, forKey: "size")
    }
}

final class MeasurementTwinChild: MeasurementTwinBase {
    override init(size: Int) { super.init(size: size) }
    required init?(coder: NSCoder) { super.init(coder: coder) }
}

/// An error as its domain and code only.
private func errorInfo(_ error: any Error) -> [String: Any] {
    let ns = error as NSError
    return ["domain": ns.domain, "code": ns.code]
}

func probe_Foundation_Measurement_secure_own_coder_twin(_ r: Recorder) {
    r.record("subclassSupports", MeasurementTwinChild.supportsSecureCoding)
    do {
        _ = try NSKeyedArchiver.archivedData(withRootObject: [MeasurementTwinChild(size: 12)] as NSArray, requiringSecureCoding: true)
        r.record("archived", true)
    } catch {
        r.record("error", errorInfo(error))
    }
}
