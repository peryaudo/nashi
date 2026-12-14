// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_NSCoding_o1_secure_shared_uuid(_ r: Recorder) {
    guard let object = NSUUID(uuidString: "00112233-4455-4677-8899-AABBCCDDEEFF") else {
        r.record("constructed", false)
        return
    }
    let writer = NSKeyedArchiver(requiringSecureCoding: true)
    writer.encode(object, forKey: "first")
    writer.encode(object, forKey: "second")
    writer.finishEncoding()
    r.record("write_error", (writer.error as NSError?)?.code)

    guard let reader = try? NSKeyedUnarchiver(forReadingFrom: writer.encodedData) else {
        r.record("opened", false)
        return
    }
    reader.requiresSecureCoding = true
    reader.decodingFailurePolicy = .setErrorAndReturn
    let allowed: [AnyClass] = [NSUUID.self]
    let first = reader.decodeObject(of: allowed, forKey: "first") as? NSUUID
    r.record("first_error", (reader.error as NSError?)?.code)
    let second = reader.decodeObject(of: allowed, forKey: "second") as? NSUUID
    r.record("second_error", (reader.error as NSError?)?.code)

    r.record("first_value", first?.uuidString)
    r.record("second_value", second?.uuidString)
    if let first, let second {
        r.record("same_instance", first === second)
    }
}
