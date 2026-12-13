// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

// Part 3 of 6 of one fixed identifier list: es_PY through iu_CA.
func probe_Foundation_String_format_locale_symbols_domain_3(_ r: Recorder) {
    let identifiers = """
        es_PY es_SV es_TC es_TT es_US es_UY es_VC es_VE es_VG es_VI
        et et_EE eu eu_ES ewo ewo_CM fa fa_AF fa_IR ff
        ff_Adlm ff_Adlm_BF ff_Adlm_CM ff_Adlm_GH ff_Adlm_GM ff_Adlm_GN ff_Adlm_GW ff_Adlm_LR ff_Adlm_MR ff_Adlm_NE
        ff_Adlm_NG ff_Adlm_SL ff_Adlm_SN ff_Latn ff_Latn_BF ff_Latn_CM ff_Latn_GH ff_Latn_GM ff_Latn_GN ff_Latn_GW
        ff_Latn_LR ff_Latn_MR ff_Latn_NE ff_Latn_NG ff_Latn_SL ff_Latn_SN fi fi_FI fil fil_PH
        fo fo_DK fo_FO fr fr_BE fr_BF fr_BI fr_BJ fr_BL fr_CA
        fr_CD fr_CF fr_CG fr_CH fr_CI fr_CM fr_DJ fr_DZ fr_FR fr_GA
        fr_GF fr_GN fr_GP fr_GQ fr_HT fr_KM fr_LU fr_MA fr_MC fr_MF
        fr_MG fr_ML fr_MQ fr_MR fr_MU fr_NC fr_NE fr_PF fr_PM fr_RE
        fr_RW fr_SC fr_SN fr_SY fr_TD fr_TG fr_TN fr_VU fr_WF fr_YT
        fur fur_IT fy fy_NL ga ga_GB ga_IE gaa gaa_GH gd
        gd_GB gez gez_ER gez_ET gl gl_ES gn gn_PY gsw gsw_CH
        gsw_FR gsw_LI gu gu_IN guz guz_KE gv gv_IM ha ha_GH
        ha_NE ha_NG haw haw_US he he_IL hi hi_IN hi_Latn hi_Latn_IN
        hmn hmn_CN hr hr_BA hr_HR hsb hsb_DE hu hu_HU hy
        hy_AM ia ia_001 id id_ID ie ie_EE ig ig_NG ii
        ii_CN inh io io_001 is is_IS it it_CH it_IT it_SM
        it_VA iu iu_CA
        """
    for identifier in identifiers.split(whereSeparator: { $0.isWhitespace }).map(String.init) {
        let locale = Locale(identifier: identifier)
        let text = String(format: "%ld|%.1f|%e", locale: locale, -1234567, 12345.5, 1234.5)
        r.record(identifier, [locale.groupingSeparator ?? "nil", locale.decimalSeparator ?? "nil", text])
    }
}
