// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_NSCoding_o1_secure_shared_array(_ r: Recorder) {
    let object = NSMutableArray(array: ["element"])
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
    let allowed: [AnyClass] = [NSArray.self, NSString.self]
    let first = reader.decodeObject(of: allowed, forKey: "first") as? NSArray
    r.record("first_error", (reader.error as NSError?)?.code)
    let second = reader.decodeObject(of: allowed, forKey: "second") as? NSArray
    r.record("second_error", (reader.error as NSError?)?.code)

    r.record("first_count", first?.count)
    r.record("second_count", second?.count)
    if let first, let second {
        r.record("same_instance", first === second)
    }
}
