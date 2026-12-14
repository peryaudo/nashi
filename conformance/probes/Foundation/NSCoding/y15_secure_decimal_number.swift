// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_NSCoding_y15_secure_decimal_number(_ r: Recorder) {
    let object = NSDecimalNumber(mantissa: 12345, exponent: -2, isNegative: false)
    let data: Data
    do {
        data = try NSKeyedArchiver.archivedData(withRootObject: object, requiringSecureCoding: true)
        r.record("wrote", true)
    } catch {
        let failure = error as NSError
        r.record("write_error", ["domain": failure.domain, "code": failure.code] as [String: Any])
        return
    }

    let allowed: [AnyClass] = [NSDecimalNumber.self, NSNumber.self]
    do {
        let decoded = try NSKeyedUnarchiver.unarchivedObject(ofClasses: allowed, from: data)
        r.record("decoded", decoded != nil)
        r.record("is_decimal_number", decoded is NSDecimalNumber)
        r.record("value", (decoded as? NSNumber)?.doubleValue)
    } catch {
        let failure = error as NSError
        r.record("read_error", ["domain": failure.domain, "code": failure.code] as [String: Any])
    }
}
