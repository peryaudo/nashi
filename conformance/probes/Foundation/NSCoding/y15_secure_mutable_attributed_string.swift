// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_NSCoding_y15_secure_mutable_attributed_string(_ r: Recorder) {
    let key = NSAttributedString.Key("probe.y15.number")
    let object = NSMutableAttributedString(string: "plain")
    object.addAttribute(key, value: NSNumber(value: 7), range: NSRange(location: 1, length: 2))
    let data: Data
    do {
        data = try NSKeyedArchiver.archivedData(withRootObject: object, requiringSecureCoding: true)
        r.record("wrote", true)
    } catch {
        let failure = error as NSError
        r.record("write_error", ["domain": failure.domain, "code": failure.code] as [String: Any])
        return
    }

    let allowed: [AnyClass] = [NSMutableAttributedString.self, NSAttributedString.self, NSString.self, NSNumber.self, NSDictionary.self, NSArray.self, NSData.self]
    do {
        let decoded = try NSKeyedUnarchiver.unarchivedObject(ofClasses: allowed, from: data)
        r.record("decoded", decoded != nil)
        r.record("is_mutable_attributed_string", decoded is NSMutableAttributedString)
        if let string = decoded as? NSAttributedString {
            r.record("text", string.string)
            r.record("numbers", (0..<string.length).map {
                (string.attribute(key, at: $0, effectiveRange: nil) as? NSNumber)?.intValue
            })
        }
    } catch {
        let failure = error as NSError
        r.record("read_error", ["domain": failure.domain, "code": failure.code] as [String: Any])
    }
}
