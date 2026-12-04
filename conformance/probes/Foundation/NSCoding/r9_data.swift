// SPDX-License-Identifier: Apache-2.0
// R9: Data([1, 2, 3]) and Data() bridged, each read as NSData: the bytes.
import Foundation
import ProbeKit

func probe_Foundation_NSCoding_r9_data(_ r: Recorder) {
    var out: [[Int]?] = []
    for bytes in [[UInt8]([1, 2, 3]), []] {
        let data = (try? NSKeyedArchiver.archivedData(withRootObject: Data(bytes), requiringSecureCoding: true)) ?? Data()
        let decoded = try? NSKeyedUnarchiver.unarchivedObject(ofClass: NSData.self, from: data)
        out.append(decoded.map { Array($0 as Data).map { Int($0) } })
    }
    r.record("bytes", out)
}
