// SPDX-License-Identifier: Apache-2.0
// O7: for one root decoded with unarchivedObject(ofClass:from:), the number of times init(coder:)
// ran.
import Foundation
import ProbeKit

final class NSC_o7_init_count_Counted: NSObject, NSSecureCoding {
    nonisolated(unsafe) static var encodes = 0
    nonisolated(unsafe) static var inits = 0
    static var supportsSecureCoding: Bool { true }
    override init() {
        super.init()
    }
    init?(coder: NSCoder) {
        NSC_o7_init_count_Counted.inits += 1
        super.init()
    }
    func encode(with coder: NSCoder) {
        NSC_o7_init_count_Counted.encodes += 1
        coder.encode(Int(1), forKey: "v")
    }
}

func probe_Foundation_NSCoding_o7_init_count(_ r: Recorder) {
    NSC_o7_init_count_Counted.encodes = 0
    NSC_o7_init_count_Counted.inits = 0
    let node = NSC_o7_init_count_Counted()
    let data = (try? NSKeyedArchiver.archivedData(withRootObject: node, requiringSecureCoding: true)) ?? Data()
    let decoded = try? NSKeyedUnarchiver.unarchivedObject(ofClass: NSC_o7_init_count_Counted.self, from: data)
    r.record("decoded", decoded != nil)
    r.record("encode_with_runs", NSC_o7_init_count_Counted.encodes)
    r.record("init_coder_runs", NSC_o7_init_count_Counted.inits)
    NSC_o7_init_count_Counted.encodes = 0
    NSC_o7_init_count_Counted.inits = 0
}
