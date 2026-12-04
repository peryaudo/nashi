// SPDX-License-Identifier: Apache-2.0
// O7: as the public probe o7_encode_count, with the object under three keys.
import Foundation
import ProbeKit

/// The archive an archiver from init(requiringSecureCoding: true) makes of what `body` encodes.
private func keyedArchive(_ body: (NSKeyedArchiver) -> Void) -> Data {
    let archiver = NSKeyedArchiver(requiringSecureCoding: true)
    body(archiver)
    archiver.finishEncoding()
    return archiver.encodedData
}

/// An unarchiver from init(forReadingFrom:), or nil if it threw.
private func reader(_ data: Data) -> NSKeyedUnarchiver? {
    try? NSKeyedUnarchiver(forReadingFrom: data)
}

final class NSC_o7_encode_count_other_Counted: NSObject, NSSecureCoding {
    nonisolated(unsafe) static var encodes = 0
    nonisolated(unsafe) static var inits = 0
    static var supportsSecureCoding: Bool { true }
    override init() {
        super.init()
    }
    init?(coder: NSCoder) {
        NSC_o7_encode_count_other_Counted.inits += 1
        super.init()
    }
    func encode(with coder: NSCoder) {
        NSC_o7_encode_count_other_Counted.encodes += 1
        coder.encode(Int(1), forKey: "v")
    }
}

func probe_Foundation_NSCoding_o7_encode_count_other(_ r: Recorder) {
    NSC_o7_encode_count_other_Counted.encodes = 0
    NSC_o7_encode_count_other_Counted.inits = 0
    let node = NSC_o7_encode_count_other_Counted()
    let data = keyedArchive { a in
        a.encode(node, forKey: "k1")
        a.encode(node, forKey: "k2")
        a.encode(node, forKey: "k3")
    }
    r.record("encode_with_runs", NSC_o7_encode_count_other_Counted.encodes)
    let u = reader(data)
    let decoded = [u?.decodeObject(of: NSC_o7_encode_count_other_Counted.self, forKey: "k1"), u?.decodeObject(of: NSC_o7_encode_count_other_Counted.self, forKey: "k2"), u?.decodeObject(of: NSC_o7_encode_count_other_Counted.self, forKey: "k3")]
    r.record("decoded", decoded.map { $0 != nil })
    r.record("init_coder_runs", NSC_o7_encode_count_other_Counted.inits)
    r.record("all_identical", decoded.allSatisfy { $0 != nil && $0 === decoded[0] })
    NSC_o7_encode_count_other_Counted.encodes = 0
    NSC_o7_encode_count_other_Counted.inits = 0
}
