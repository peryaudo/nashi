// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_JSONSerialization_write_key_with_unpaired_utf16(_ r: Recorder) {
    let units: [UInt16] = [0x0061, 0xD800, 0x0062]
    let key = NSString(characters: units, length: units.count)
    let object = NSDictionary(object: 1, forKey: key)
    let storedKey = object.keyEnumerator().nextObject() as? NSString
    let storedUnits = storedKey.map { key in
        (0..<key.length).map { key.character(at: $0) }
    }
    r.record("keyUTF16", storedUnits)
    guard storedUnits == units else { return }

    do {
        let data = try JSONSerialization.data(withJSONObject: object, options: [])
        r.record("bytes", Array(data))
    } catch {
        let error = error as NSError
        r.record("errorDomain", error.domain)
        r.record("errorCode", error.code)
    }
}
