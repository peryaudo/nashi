// SPDX-License-Identifier: Apache-2.0
// U2: the raw strings of the five change keys.
import Foundation
import ProbeKit

func probe_Foundation_KVO_u2_change_key_raw_values(_ r: Recorder) {
    r.record("indexes", NSKeyValueChangeKey.indexesKey.rawValue)
    r.record("kind", NSKeyValueChangeKey.kindKey.rawValue)
    r.record("new", NSKeyValueChangeKey.newKey.rawValue)
    r.record("prior", NSKeyValueChangeKey.notificationIsPriorKey.rawValue)
    r.record("old", NSKeyValueChangeKey.oldKey.rawValue)
}
