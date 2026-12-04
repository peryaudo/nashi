// SPDX-License-Identifier: Apache-2.0
// R8: NSNotification without userInfo archived without secure coding and read with
// unarchiveTopLevelObjectWithData(_:): whether userInfo decodes as nil. May end the process.
import Foundation
import ProbeKit

/// An error as its domain and code only.
private func errorInfo(_ error: (any Error)?) -> [String: Any]? {
    guard let error = error else { return nil }
    let ns = error as NSError
    return ["domain": ns.domain, "code": ns.code]
}

func probe_Foundation_NSCoding_r8_notification_no_userinfo(_ r: Recorder) {
    let root = NSNotification(name: .init("probe.n"), object: nil, userInfo: nil)

    var archived = false
    var data = Data()
    do {
        data = try NSKeyedArchiver.archivedData(withRootObject: root, requiringSecureCoding: false)
        archived = true
    } catch {
        r.record("archive_error", errorInfo(error))
    }
    r.record("archived", archived)
    var threw = false
    var caught: (any Error)? = nil
    var result: Any? = nil
    do {
        result = try NSKeyedUnarchiver.unarchiveTopLevelObjectWithData(data)
    } catch {
        threw = true
        caught = error
    }
    r.record("threw", threw)
    r.record("error", errorInfo(caught))

    let note = result as? NSNotification
    r.record("name", note?.name.rawValue)
    r.record("object_is_nil", note.map { $0.object == nil })
    r.record("user_info_is_nil", note.map { $0.userInfo == nil })
    r.record("user_info_k", (note?.userInfo?["k"] as? NSNumber)?.intValue)
}
