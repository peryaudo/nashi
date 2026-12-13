// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_Locale_list_membership_other(_ r: Recorder) {
    let avail = Locale.availableIdentifiers
    for s in ["de_DE", "ja_JP", "fr_CA", "sr_Latn_RS", "xx_YY"] { r.record("avail:" + s, avail.contains(s)) }
    let regions = Locale.isoRegionCodes
    for s in ["DE", "JP", "419", "AQ", "XK"] { r.record("region:" + s, regions.contains(s)) }
    let cur = Locale.isoCurrencyCodes
    for s in ["EUR", "JPY", "BTC", "CHF"] { r.record("cur:" + s, cur.contains(s)) }
}
