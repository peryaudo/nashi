// SPDX-License-Identifier: Apache-2.0
import Foundation
import DeviceCheck
import ProbeKit

@MainActor
func probe_DeviceCheck_AppAttest_error_cast_from_nserror(_ r: Recorder) {
    let known: any Error = NSError(domain: DCErrorDomain, code: 1)
    let cast = known as? DCError
    r.record("cast", cast != nil)
    r.record("castCode", cast?.code.rawValue)
    let unknown: any Error = NSError(domain: DCErrorDomain, code: 99)
    let other = unknown as? DCError
    r.record("unknownCast", other != nil)
    r.record("unknownCode", other?.errorCode)
    r.record("unknownCodeNumber", other?.code.rawValue)
    let foreign: any Error = NSError(domain: "example", code: 1)
    r.record("foreignCast", foreign is DCError)
    let noted: any Error = NSError(domain: DCErrorDomain, code: 3, userInfo: ["note": "kept"])
    let carried = noted as? DCError
    r.record("notedCode", carried?.code.rawValue)
    r.record("notedKeys", carried?.userInfo.keys.sorted())
    r.record("notedValue", carried?.userInfo["note"] as? String)
    r.record("notedEqualMade", carried.map { $0 == DCError(.invalidKey, userInfo: ["note": "kept"]) })
    r.record("notedEqualPlain", carried.map { $0 == DCError(.invalidKey) })
}
