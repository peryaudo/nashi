// SPDX-License-Identifier: Apache-2.0
// Y10b: Bool, Double and a Codable struct through encodeEncodable and decodeDecodable.
import Foundation
import ProbeKit

private struct NSCy10b_Pair: Codable, Equatable { var a: Int; var b: String }

func probe_Foundation_NSCoding_y10b_encodable_scalar_roundtrip(_ r: Recorder) {
    let archiver = NSKeyedArchiver(requiringSecureCoding: false)
    var threw: [Bool] = []
    do { try archiver.encodeEncodable(true, forKey: "bool") } catch { threw.append(true) }
    do { try archiver.encodeEncodable(1.5, forKey: "double") } catch { threw.append(true) }
    do { try archiver.encodeEncodable(NSCy10b_Pair(a: 3, b: "x"), forKey: "pair") } catch { threw.append(true) }
    archiver.finishEncoding()
    r.record("threw", threw.count)
    guard let u = try? NSKeyedUnarchiver(forReadingFrom: archiver.encodedData) else { r.record("reader", false); return }
    u.requiresSecureCoding = false
    r.record("bool", try? u.decodeTopLevelDecodable(Bool.self, forKey: "bool"))
    r.record("double", try? u.decodeTopLevelDecodable(Double.self, forKey: "double"))
    let pair = try? u.decodeTopLevelDecodable(NSCy10b_Pair.self, forKey: "pair")
    r.record("pair_equal", pair == NSCy10b_Pair(a: 3, b: "x"))
}
