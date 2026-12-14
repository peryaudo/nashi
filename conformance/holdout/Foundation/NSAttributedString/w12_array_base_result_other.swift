// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_NSAttributedString_w12_array_base_result_other(_ r: Recorder) {
    let original = NSArray(array: ["elm", "pine", "oak"])
    do {
        let data = try NSKeyedArchiver.archivedData(withRootObject: original, requiringSecureCoding: true)
        let expectedClass: NSArray.Type = NSMutableArray.self
        let decoded: NSArray? = try NSKeyedUnarchiver.unarchivedObject(ofClass: expectedClass, from: data)
        guard let decoded else {
            r.record("status", "nil")
            return
        }
        r.record("status", "decoded")
        let object: NSObject = decoded
        r.record("base", object.isKind(of: NSArray.self))
        r.record("mutable", object.isKind(of: NSMutableArray.self))
        r.record("equal", object.isEqual(original))
    } catch {
        let error = error as NSError
        r.record("status", "error")
        r.record("domain", error.domain)
        r.record("code", error.code)
    }
}
